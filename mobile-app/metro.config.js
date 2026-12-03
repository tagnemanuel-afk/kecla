const { getDefaultConfig } = require('expo/metro-config');

const config = getDefaultConfig(__dirname);

config.resolver = config.resolver || {};
config.resolver.blockList = [
  /.*[\\/]\.[^\\/]+[\\/]scripts[\\/]build.*/,
  /.*[\\/]node_modules[\\/].*[\\/]\.[^\\/]+-.*/
];

module.exports = config;
