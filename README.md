# Fan Control System

A configurable fan control system for Linux that automatically adjusts fan speeds based on CPU temperature.

## Features

- 📊 **Configurable Temperature Curve**: Define custom temperature-to-fan-speed mappings
- 🔄 **Smooth Interpolation**: Linear interpolation between temperature steps for smooth fan control
- 🛡️ **Error Handling**: Robust error handling with clear feedback
- 🔧 **Easy Configuration**: Simple text-based configuration file
- 📈 **Real-time Monitoring**: Live temperature reading and fan control status

## Quick Start

### 1. Install Dependencies

```bash
# Install required packages
sudo pacman -S rust cargo  # Arch Linux
# or
sudo apt install rust cargo  # Ubuntu/Debian
```

### 2. Set Up Permissions

Copy the UDEV rule to allow user access to PWM files:

```bash
sudo cp 99-fanctl.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
sudo udevadm trigger
```

### 3. Configure Fan Curve

Edit `fanctl.conf` to define your temperature curve:

```bash
# Example configuration
30:20    # 30°C -> 20% fan speed
40:30    # 40°C -> 30% fan speed  
50:50    # 50°C -> 50% fan speed
60:70    # 60°C -> 70% fan speed
70:90    # 70°C -> 90% fan speed
80:100   # 80°C -> 100% fan speed
```

### 4. Run the Program

```bash
# Run with current permissions
cargo run

# Or run with sudo for immediate access
sudo cargo run
```

## Configuration File Format

The `fanctl.conf` file uses a simple format:

```
# Comments start with #
temperature_celsius:fan_speed_percentage
```

### Example Configuration

```bash
# Quiet operation for low temperatures
30:20
35:25
40:30

# Aggressive cooling for high temperatures  
60:80
70:95
80:100
```

### Configuration Rules

- Temperatures must be in Celsius
- Fan speeds must be between 0 and 100%
- The system will interpolate between points for smooth control
- Empty lines and comments (starting with #) are ignored
- If no config file exists, default values are used

## How It Works

1. **Temperature Reading**: The program reads CPU temperature from hardware sensors
2. **Curve Lookup**: It finds the appropriate fan speed based on your configuration
3. **Interpolation**: For temperatures between defined points, it calculates intermediate speeds
4. **Fan Control**: It sets the PWM signal to control fan speed
5. **Monitoring**: It displays real-time status and results

## Example Output

```
🔧 Fan Control System Starting...
📋 Loaded configuration from fanctl.conf
Temperature curve:
  30.0°C -> 20%
  40.0°C -> 30%
  50.0°C -> 50%
  60.0°C -> 70%
  70.0°C -> 90%
  80.0°C -> 100%

🌡️  Reading temperatures:
  hwmon0: AC
    temp1: 60.0°C
  hwmon1: acpitz
    temp1: 60.0°C
  hwmon7: thinkpad
    CPU: 60.0°C
    temp3: 46.0°C
    temp4: 0.0°C
    temp5: 47.0°C
    temp6: 32.0°C
    temp7: 48.0°C
    temp8: 0.0°C
  hwmon8: coretemp
    Package id 0: 65.0°C
    Core 0: 55.0°C
    Core 1: 57.0°C
    Core 2: 54.0°C
    Core 3: 54.0°C
    Core 4: 54.0°C
    Core 5: 56.0°C
    Core 6: 54.0°C
    Core 7: 55.0°C
  hwmon9: iwlwifi_1
    temp1: 51.0°C

📊 Temperature Analysis:
  Current CPU temperature: 60.0°C
  Desired fan speed: 70%

💨 Controlling fans:
  ✅ Set fan to 70% (temp: 60.0°C)

✅ Fan control cycle completed.
```

## Troubleshooting

### Permission Errors

If you see "InsufficientRights" errors:

1. Ensure the UDEV rule is installed:
   ```bash
   sudo cp 99-fanctl.rules /etc/udev/rules.d/
   ```

2. Check file permissions:
   ```bash
   ls -la /sys/class/hwmon/hwmon7/pwm1*
   # Should show: -rw-rw-rw- (666)
   ```

3. Run with sudo temporarily:
   ```bash
   sudo cargo run
   ```

### No Fans Detected

If no controllable fans are found:
- Your system may not expose PWM control through hwmon
- Check if your hardware supports software fan control
- Verify your system's fan control capabilities

### Configuration Errors

If the config file fails to load:
- Check syntax: `temperature:fan_speed`
- Ensure temperatures and speeds are valid numbers
- Verify the file exists in the current directory

## Advanced Usage

### Custom Temperature Curves

For gaming systems, you might want more aggressive cooling:

```bash
# Gaming configuration
40:40
50:60
60:80
70:95
75:100
```

For quiet office use:

```bash
# Quiet configuration  
35:25
45:35
55:50
65:70
75:90
```

### Monitoring Multiple Sensors

The program automatically detects and reads from all available temperature sensors, focusing on the CPU temperature for fan control decisions.

## License

This project is licensed under the MIT License.

## Contributing

Feel free to submit issues and enhancement requests!