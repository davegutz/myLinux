#!/bin/bash
TIME=$(date +"%I:%M %p")
DATE=$(date +"%a, %b %d")

echo "$TIME"
echo "$DATE"

python3 - << 'EOF' 2>/dev/null
import urllib.request, json, datetime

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
    tomorrow = data["weather"][1] if len(data["weather"]) > 1 else today

    cur_desc = cur["weatherDesc"][0]["value"].strip()
    cur_temp = cur["temp_F"]
    cur_feels = cur["FeelsLikeF"]
    cur_wind_dir = cur["winddir16Point"]
    cur_wind_spd = cur["windspeedMiles"]

    now_hour = datetime.datetime.now().hour
    overnight_temps = [
        int(h["tempF"]) for h in today["hourly"] if int(h["time"]) >= 1800
    ] + [
        int(h["tempF"]) for h in tomorrow["hourly"] if int(h["time"]) <= 900
    ]
    morning_temps = [
        int(h["tempF"]) for h in today["hourly"] if int(h["time"]) <= 900
    ]

    if now_hour < 6:
        # Pre-dawn: today's morning low comes before today's afternoon high
        lo = min(morning_temps) if morning_temps else today["mintempF"]
        hi = today["maxtempF"]
        desc = today["hourly"][4]["weatherDesc"][0]["value"].strip()
        forecast_temps = f"Low: {lo}°F, High: {hi}°F"
    elif now_hour < 16:
        # Daytime: today's high comes before tonight/tomorrow morning's low
        hi = today["maxtempF"]
        lo = min(overnight_temps) if overnight_temps else today["mintempF"]
        desc = today["hourly"][4]["weatherDesc"][0]["value"].strip()
        forecast_temps = f"High: {hi}°F, Low: {lo}°F"
    else:
        # Evening: tonight/tomorrow morning's low comes before tomorrow's high
        lo = min(overnight_temps) if overnight_temps else tomorrow["mintempF"]
        hi = tomorrow["maxtempF"]
        desc = tomorrow["hourly"][4]["weatherDesc"][0]["value"].strip()
        forecast_temps = f"Low: {lo}°F, High: {hi}°F"

    print(f"presently: {cur_desc}, {cur_temp}°F (feels like {cur_feels}°F) Wind: {cur_wind_dir} {cur_wind_spd}mph")
    print(f"Forecast: {desc}, {forecast_temps}")
except Exception:
    pass
EOF
