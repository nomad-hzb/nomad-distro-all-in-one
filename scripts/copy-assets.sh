
#!/bin/sh

# This script was created while setting up the nomad-distro-all-in-one
# It provides the possibility to copy custom logos into the app container

copy_assets() {
    if [ -f "/assets/$VARIANT/$1" ]; then
        if docker cp /assets/$VARIANT/$1 nomad_oasis_app:$2; then
            echo "copied /assets/$VARIANT/$1 to nomad_oasis_app:$2"
        else echo "failed to copy /assets/$VARIANT/$1 to nomad_oasis_app:$2"
        fi
    else echo "no $1 found for $VARIANT to replace $2"
    fi
}

sleep 10
if [ -d "/assets/$VARIANT" ]; then
    echo "asset directory for $VARIANT found."
    copy_assets "favicon.ico" "/app/run/gui/favicon.ico"
    copy_assets "favicon.ico" "/app/run/gui_configured/favicon.ico"
    copy_assets "favicon.png" "/app/run/gui/favicon.png"
    copy_assets "favicon.png" "/app/run/gui_configured/favicon.png"
    copy_assets "favicon-hres.png" "/app/run/gui/favicon-hres.png"
    copy_assets "favicon-hres.png" "/app/run/gui_configured/favicon-hres.png"
    copy_assets "nomad.png" "/app/run/gui/nomad.png"
    copy_assets "nomad.png" "/app/run/gui_configured/nomad.png"
    copy_assets "nomad-oasis.png" "/app/run/gui/nomad-oasis.png"
    copy_assets "nomad-oasis.png" "/app/run/gui_configured/nomad-oasis.png"
    copy_assets "nomad_logo_full_light-B69mFFab.svg" "/app/run/gui/assets/nomad_logo_full_light-B69mFFab.svg"
    copy_assets "nomad_logo_full_dark-CJ3Ash1h.svg" "/app/run/gui/assets/nomad_logo_full_dark-CJ3Ash1h.svg"
else echo "no asset directory for $VARIANT found. nothing to do."
fi