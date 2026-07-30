#!/usr/bin/env node
const { spawn } = require('child_process');
const { readFileSync, existsSync } = require('fs');
const { resolve, join } = require('path');

const root = resolve(__dirname, '..', '..', '..', '..');
const envPath = join(root, '.env');

if (!existsSync(envPath)) {
  process.stderr.write('ERROR: .env no encontrado en la raiz del proyecto. Copia _pda/_config/custom/.env.example como .env y completa tus valores.\n');
  process.exit(1);
}

const envVars = {};
for (const line of readFileSync(envPath, 'utf-8').split(/\r?\n/)) {
  const trimmed = line.trim();
  if (!trimmed || trimmed.startsWith('#')) continue;
  const eqIndex = trimmed.indexOf('=');
  if (eqIndex === -1) continue;
  envVars[trimmed.slice(0, eqIndex).trim()] = trimmed.slice(eqIndex + 1).trim();
}

const org = envVars.AZURE_DEVOPS_ORG;
if (!org) {
  process.stderr.write('ERROR: AZURE_DEVOPS_ORG no definida en .env\n');
  process.exit(1);
}

const args = [
  '-y', '@azure-devops/mcp@latest',
  org,
  '--authentication', 'interactive',
  '--domains', 'all'
];

const child = spawn('npx', args, {
  stdio: 'inherit',
  shell: true,
  env: { ...process.env, ...envVars, npm_config_registry: 'https://registry.npmjs.org/' }
});

child.on('error', (err) => {
  process.stderr.write(`ERROR: ${err.message}\n`);
  process.exit(1);
});

child.on('exit', (code) => process.exit(code ?? 1));
