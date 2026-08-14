const buildVueConfig = require('./vue.config-builder')

module.exports = buildVueConfig({
  appFlavour: 'Workflows',
  appName: 'workflow',
  appLabel: 'Koel AI Workflows',
  theme: 'koel-base',
  packageAlias: 'koel-ai-webapp-workflow',
})
