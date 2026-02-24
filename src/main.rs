mod config;

use libmedium::{ parse_hwmons, sensors::sync_sensors::{SyncSensor, pwm::WriteablePwmSensor, temp::TempSensor}, units::Pwm};
use std::process::Command;
use anyhow::Result;
use tracing::{info, warn, error, debug};

fn set_pwm_permissions() {
    // Set permissions for PWM files to allow user access
    let _ = Command::new("sudo")
        .args(&["chmod", "666", "/sys/class/hwmon/hwmon7/pwm1", "/sys/class/hwmon/hwmon7/pwm1_enable"])
        .output();
}

fn main() -> Result<()> {
    tracing_subscriber::fmt()
        .with_env_filter("fanctl=info")
        .with_ansi(false)
        // .without_time()
        .init();

    info!("Fan Control System Starting...");
    
    // Load configuration from multiple locations
    let config = match config::FanConfig::from_file("/etc/fanctl.conf") {
        Ok(cfg) => {
            info!("Loaded configuration from /etc/fanctl.conf");
            cfg.print_curve();
            cfg
        },
        Err(_) => match config::FanConfig::from_file("~/.config/fanctl.conf") {
            Ok(cfg) => {
                info!("Loaded configuration from ~/.config/fanctl.conf");
                cfg.print_curve();
                cfg
            },
            Err(_) => match config::FanConfig::from_file("fanctl.conf") {
                Ok(cfg) => {
                    info!("Loaded configuration from fanctl.conf");
                    cfg.print_curve();
                    cfg
                },
                Err(e) => {
                    warn!("Could not load any configuration file: {}. Using default configuration.", e);
                    config::FanConfig::new()
                }
            }
        }
    };
    
    // Set permissions before trying to access PWM
    set_pwm_permissions();
    
    // Daemonize: run in an infinite loop
    loop {
        let hwmons = parse_hwmons().unwrap();
        let mut core_temp = 0.0;
        
        // Read temperatures
        info!("Reading temperatures:");
        for hwmon in &hwmons {
            debug!("  hwmon{}: {}", hwmon.index(), hwmon.name());
            for (_, temp) in hwmon.temps() {
                let temp_r = temp.read_input();
                if temp_r.is_err() {
                    continue;
                }
                let temp_c: f64 = temp_r.unwrap().as_millidegrees_celsius() as f64;
                if temp.name().eq("CPU") {
                    core_temp = temp_c/1000.0;
                }
                debug!("    {}: {:.1}°C", temp.name(), temp_c / 1000.0);
            }
        }

        // Calculate desired fan speed
        let desired_speed = config.get_fan_speed(core_temp as f32);
        debug!("Temperature Analysis:");
        debug!("  Current CPU temperature: {:.1}°C", core_temp);
        debug!("  Desired fan speed: {:.0}%", desired_speed);

        // Set permissions again before PWM control
        set_pwm_permissions();
        
        // Control fans
        info!("Controlling fans:");
        let mut fans_controlled = 0;
        
        for hwmon in &hwmons {
            for (_, pwm) in hwmon.writeable_pwms() {
                match pwm.write_enable(libmedium::units::PwmEnable::ManualControl) {
                    Ok(_) => {
                        match pwm.write_pwm(Pwm::try_from_percent(desired_speed as f64).unwrap()) {
                            Ok(_) => {
                                info!("Set fan to {:.0}% (temp: {:.1}°C)", desired_speed, core_temp);
                                fans_controlled += 1;
                            },
                            Err(e) => error!("Failed to set fan speed: {:?}", e),
                        }
                    },
                    Err(e) => error!(" Failed to enable manual PWM control: {:?}", e),
                }
            }
        }
        
        if fans_controlled == 0 {
            warn!("No controllable fans found!");
        } else {
            info!("Successfully controlled {} fan(s)", fans_controlled);
        }
        
        info!("Fan control cycle completed.");
        
        // Wait before next iteration
        std::thread::sleep(std::time::Duration::from_secs(5));
    }
}
