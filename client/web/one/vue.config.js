const buildVueConfig = require('./vue.config-builder')

module.exports = buildVueConfig({
  appFlavour: 'One',
  appName: 'one',
  appLabel: 'Koel AI',
  theme: 'koel-base',
  packageAlias: 'koel-ai-webapp-one',
})
