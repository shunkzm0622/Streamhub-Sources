const fs = require('node:fs');
const [workingPath, previousPath] = process.argv.slice(2);
const catalog = JSON.parse(fs.readFileSync(workingPath, 'utf8'));
const previous = JSON.parse(fs.readFileSync(previousPath, 'utf8'));
const byId = new Map(catalog.map(channel => [channel.id, channel]));
const seen = new Set(catalog.flatMap(channel => channel.servers.map(server => new URL(server.url).href)));

for (const channel of previous) {
  const extra = channel.servers.filter(server => {
    const url = new URL(server.url).href;
    if (seen.has(url)) return false;
    seen.add(url);
    return true;
  });
  if (!extra.length) continue;

  const current = byId.get(channel.id);
  if (current) {
    const labels = new Set(current.servers.map(server => server.name));
    for (const server of extra) {
      let label = server.name;
      let number = current.servers.length + 1;
      while (labels.has(label)) label = 'Server ' + number++;
      labels.add(label);
      current.servers.push({...server, name:label});
    }
  } else {
    const added = {...channel, servers:extra};
    catalog.push(added);
    byId.set(added.id, added);
  }
}

fs.writeFileSync(workingPath, JSON.stringify(catalog) + '\n');
