SELECT ts, name FROM slice WHERE name GLOB 'Nav.enter *' OR name GLOB 'Nav.exit *' ORDER BY ts
