#!/bin/bash
TIME=$(date +"%I:%M %p")
DATE=$(date +"%a, %b %d")

echo "$TIME"
echo "$DATE"

python3 - << 'EOF' 2>/dev/null
import urllib.request, json

try:
    req = urllib.request.Request(
        "https://wttr.in/Meredith,NH?format=j1",
        #"https://wttr.in/Buenos+Aires,Argentina?format=j1",
        headers={"User-Agent": "curl/7.68.0"}
    )
    with urllib.request.urlopen(req, timeout=4) as resp:
        data = json.loads(resp.read().decode())

    cur = data["current_condition"][0]
    today = data["weather"][0]

    cur_desc = cur["weatherDesc"][0]["value"].strip()
    cur_temp = cur["temp_F"]
    cur_feels = cur["FeelsLikeF"]
    cur_wind_dir = cur["winddir16Point"]
    cur_wind_spd = cur["windspeedMiles"]

    hi = today["maxtempF"]
    lo = today["mintempF"]
    noon_desc = today["hourly"][4]["weatherDesc"][0]["value"].strip()

    print(f"presently: {cur_desc}, {cur_temp}°F (feels like {cur_feels}°F) Wind: {cur_wind_dir} {cur_wind_spd}mph")
    print(f"Forecast: {noon_desc}, High: {hi}°F, Low: {lo}°F")
except Exception:
    pass
EOF
