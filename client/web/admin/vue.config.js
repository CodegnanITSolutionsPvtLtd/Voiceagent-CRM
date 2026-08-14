const buildVueConfig = require('./vue.config-builder')

module.exports = buildVueConfig({
  appFlavour: 'Admin Area',
  appName: 'admin',
  appLabel: 'Koel AI Admin',
  theme: 'koel-base',
  packageAlias: 'koel-ai-webapp-admin',
})
