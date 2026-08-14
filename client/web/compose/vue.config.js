const buildVueConfig = require('./vue.config-builder')

module.exports = buildVueConfig({
  appFlavour: 'Namespaces',
  appName: 'compose',
  appLabel: 'Koel AI CRM',
  theme: 'koel-base',
  packageAlias: 'koel-ai-webapp-compose',
})
