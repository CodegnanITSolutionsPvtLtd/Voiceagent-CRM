const buildVueConfig = require('./vue.config-builder')

module.exports = buildVueConfig({
  appFlavour: 'Privacy',
  appName: 'privacy',
  appLabel: 'Koel AI Privacy',
  theme: 'koel-base',
  packageAlias: 'koel-ai-webapp-privacy',
})
