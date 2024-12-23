#!/bin/sh -ef

# Create symlinks for /c and /w
for drive in c w; do
    if [ -r /mnt/$drive ] && [ ! -r /$drive ]; then
        echo "Creating symlink for /$drive"
        sudo ln -sf /mnt/$drive /$drive
    fi
done

# If we're running in WSL2, drives created as binding of some paths in existing
# physical drives through registry won't show as /mnt/$drive.
#
# We'll need to get that list from a specific registry key, and the easiest way
# to do it is through invoking Powershell.
if [ -n "$WSL_DISTRO_NAME" ]; then
    pwsh.exe -Command '(Get-ItemProperty -Path "HKLM:\\SYSTEM\\CurrentControlSet\\Control\\Session Manager\\DOS Devices").PSObject.Properties | Where-Object { $_.Name -match "^[A-Z]:$" } | ForEach-Object { "$($_.Name)`t$($_.Value)" }' | while read -r pair; do
        drive=$(echo "$pair" | cut -f1)
        fs_path=$(echo "$pair" | cut -f2 | sed "s/\n//g;s/\r//g")
        if [ $(echo "$fs_path" | cut -c1-4) = '\??\' ]; then
            win_path=$(echo "$fs_path" | cut -c5-)
            linux_path=$(echo "$win_path" | tr "\\\\" / | sed 's,^\([A-Za-z]\):,/\L\1,')
            drive_root_path=$(echo "$drive" | cut -c1 | tr A-Z a-z)
            if [ ! -r "/$drive_root_path" ]; then
                echo "Creating symlink for /$drive_root_path -> $linux_path"
                sudo ln -sf "$linux_path" "/$drive_root_path"
            fi            
        else
            echo "WARN: in 'DOS Devices', weird $drive mapping to $fs_path"
        fi
    done
fi
