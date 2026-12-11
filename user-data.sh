
#!/bin/bash
set -e

# Create the application directory
mkdir -p /var/www/selva

# Deploy the SELVA landing page
cat > /var/www/selva/index.html <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>SELVA | Run Wild</title>
<style>
body {
    background: #101810;
    color: #f4f4ed;
    font-family: Arial, sans-serif;
    text-align: center;
    margin: 0;
    padding: 100px 20px;
}
h1 {
    font-size: clamp(48px, 10vw, 80px);
    letter-spacing: 15px;
    margin-bottom: 10px;
}
h2 {
    font-size: 32px;
    font-weight: normal;
}
p {
    color: #a8b5a2;
    line-height: 1.8;
}
.launch {
    border: 1px solid #a8b5a2;
    display: inline-block;
    padding: 15px 30px;
    margin-top: 25px;
    letter-spacing: 4px;
}
footer {
    margin-top: 100px;
    font-size: 12px;
    color: #879483;
}
</style>
</head>
<body>
<h1>SELVA</h1>
<h2>RUN WILD.</h2>
<p>Premium performance running apparel.</p>
<p>Built for endurance. Inspired by nature.</p>
<div class="launch">COMING SOON</div>
<footer>
    AWS Cloud Project 03 | Scalable Architecture
    <p>Serving instance: INSTANCE_HOSTNAME</p>
</footer>
</body>
</html>
EOF

# Replace the placeholder with the current instance hostname
sed -i "s/INSTANCE_HOSTNAME/$(hostname)/g" /var/www/selva/index.html

# Configure the web server as a systemd service
cat > /etc/systemd/system/selva-web.service <<'EOF'
[Unit]
Description=SELVA Web Server
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/var/www/selva
ExecStart=/usr/bin/python3 -m http.server 80 --bind 0.0.0.0
AmbientCapabilities=CAP_NET_BIND_SERVICE
NoNewPrivileges=true
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# Reload systemd and start the application
systemctl daemon-reload
systemctl enable --now selva-web.service
