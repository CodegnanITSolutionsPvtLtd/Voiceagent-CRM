const buildVueConfig = require('./vue.config-builder')

module.exports = buildVueConfig({
  appFlavour: 'Reporter',
  appName: 'reporter',
  appLabel: 'Koel AI Reporter',
  theme: 'koel-base',
  packageAlias: 'koel-ai-webapp-reporter',
})
