use std::collections::BTreeMap;
use anyhow::{Result, Context};

#[derive(Debug, Clone)]
pub struct FanConfig {
    /// Temperature to fan speed mapping (sorted by temperature)
    temperature_curve: BTreeMap<i32, f32>,
    /// Minimum fan speed when system is cool
    min_speed: f32,
    /// Maximum fan speed for emergency cooling
    max_speed: f32,
}

impl FanConfig {
    pub fn new() -> Self {
        let mut curve: BTreeMap<i32, f32> = BTreeMap::new();
        // Default configuration
        curve.insert(30, 20.0f32);
        curve.insert(40, 30.0f32);
        curve.insert(50, 50.0f32);
        curve.insert(60, 70.0f32);
        curve.insert(70, 90.0f32);
        curve.insert(80, 100.0f32);

        Self {
            temperature_curve: curve,
            min_speed: 20.0,
            max_speed: 100.0,
        }
    }

    pub fn from_file(path: &str) -> Result<Self> {
        let content = std::fs::read_to_string(path)
            .context(format!("Failed to read config file: {}", path))?;
        
        let mut config = Self::new();
        
        for (line_num, line) in content.lines().enumerate() {
            let line = line.trim();
            if line.is_empty() || line.starts_with('#') {
                continue;
            }

            let parts: Vec<&str> = line.split(':').collect();
            if parts.len() != 2 {
                return Err(anyhow::anyhow!(
                    "Invalid config line {}: expected format 'temp:speed', got '{}'", 
                    line_num + 1, line
                ));
            }

            let temp: f32 = parts[0].trim().parse()
                .context(format!("Invalid temperature value in line {}: '{}'", line_num + 1, parts[0]))?;
            let speed: f32 = parts[1].trim().parse()
                .context(format!("Invalid speed value in line {}: '{}'", line_num + 1, parts[1]))?;

            if speed < 0.0 || speed > 100.0 {
                return Err(anyhow::anyhow!(
                    "Fan speed must be between 0 and 100, got {} in line {}", 
                    speed, line_num + 1
                ));
            }

            config.temperature_curve.insert(temp as i32, speed);
        }

        if config.temperature_curve.is_empty() {
            return Err(anyhow::anyhow!("No valid temperature/speed pairs found in config file"));
        }

        // Set min/max based on the curve
        config.min_speed = *config.temperature_curve.values().min_by(|a, b| a.partial_cmp(b).unwrap()).unwrap_or(&20.0f32);
        config.max_speed = *config.temperature_curve.values().max_by(|a, b| a.partial_cmp(b).unwrap()).unwrap_or(&100.0f32);

        Ok(config)
    }

    /// Calculate fan speed for a given temperature using linear interpolation
    pub fn get_fan_speed(&self, temperature: f32) -> f32 {
        // Find the range this temperature falls into
        let mut prev_temp = None;
        let mut prev_speed = self.min_speed;
        
        for (&temp, &speed) in &self.temperature_curve {
            if temperature as i32 <= temp {
                // Interpolate between previous point and current point
                if let Some(prev_t) = prev_temp {
                    let ratio = ((temperature as i32) - prev_t) / (temp - prev_t);
                    return prev_speed + (speed - prev_speed) * (ratio as f32);
                } else {
                    // Below the first point, use minimum speed
                    return self.min_speed;
                }
            }
            prev_temp = Some(temp);
            prev_speed = speed;
        }
        
        // Above the highest point, use maximum speed
        self.max_speed
    }

    pub fn print_curve(&self) {
        println!("Temperature curve:");
        for (temp, speed) in &self.temperature_curve {
            println!("  {:.1}°C -> {:.0}%", temp, speed);
        }
    }
}