import applyLightThemeConfig from '@kitconcept/volto-light-theme';

export default function applyConfig(config) {
  // Compose the light theme first, then apply local demo overrides.
  const nextConfig = applyLightThemeConfig(config) || config;
  nextConfig.settings = nextConfig.settings || {};
  nextConfig.settings.voltoDemoAddon = true;
  return nextConfig;
}
