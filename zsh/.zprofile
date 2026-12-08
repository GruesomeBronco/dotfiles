# Hyprland GPU order, decided at login:
#  - a monitor is plugged into the NVIDIA card (HDMI) -> render on NVIDIA, no cross-GPU copy, full 144 Hz feel
#  - nothing on NVIDIA (laptop on its own)             -> render on AMD, NVIDIA can sleep and stay cool
# Links in ~/.config/hypr/gpu point at stable PCI paths, card numbers can change between boots.
# The check runs only at login: after plugging/unplugging the monitor, log out and back in.
# To undo: delete this block and log in again.
_hypr_gpu="$HOME/.config/hypr/gpu"
_nv_connected=0
for _s in /sys/bus/pci/devices/0000:01:00.0/drm/card*/card*-*/status(N); do
    [[ "$(<$_s)" == connected ]] && _nv_connected=1
done
if (( _nv_connected )); then
    export AQ_DRM_DEVICES="$_hypr_gpu/nvidia:$_hypr_gpu/amd"
else
    export AQ_DRM_DEVICES="$_hypr_gpu/amd:$_hypr_gpu/nvidia"
fi
unset _hypr_gpu _nv_connected _s
