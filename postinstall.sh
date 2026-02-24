#!/bin/bash

set -e

echo "Setting up fanctl service and configuration..."

# Create configuration directory
mkdir -p /etc/fanctl
mkdir -p /usr/share/fanctl

# Copy default configuration if it doesn't exist
if [ ! -f /etc/fanctl.conf ]; then
    echo "Installing default configuration..."
    cp /usr/share/fanctl/fanctl.conf /etc/fanctl.conf
fi

# Enable and start the service
echo "Enabling fanctl service..."
systemctl enable fanctl.service

# Check if this is a ThinkPad and enable PWM if needed
if [ -f /sys/devices/platform/thinkpad_acpi/hwmon/hwmon*/pwm1_enable ]; then
    echo "ThinkPad detected, enabling PWM control..."
    echo 1 > /sys/devices/platform/thinkpad_acpi/hwmon/hwmon*/pwm1_enable
    # Set permissions for PWM files
    chmod 666 /sys/devices/platform/thinkpad_acpi/hwmon/hwmon*/pwm1
    chmod 666 /sys/devices/platform/thinkpad_acpi/hwmon/hwmon*/pwm1_enable
fi

# Reload udev rules
echo "Reloading udev rules..."
udevadm control --reload-rules
udevadm trigger

echo "fanctl installation completed successfully!"
echo "The service will start automatically on boot."
echo "You can manually start it with: sudo systemctl start fanctl"