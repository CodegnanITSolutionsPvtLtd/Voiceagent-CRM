const buildVueConfig = require('./vue.config-builder')

module.exports = buildVueConfig({
  appFlavour: 'Discovery',
  appName: 'discovery',
  appLabel: 'Koel AI Discovery',
  theme: 'koel-base',
  packageAlias: 'koel-ai-webapp-discovery',
})
