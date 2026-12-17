// Zentrale fachliche Vorgaben für alle neuen und bearbeiteten Landingpages.
export const LANDING_APPLICATIONS_ENDPOINT =
  "https://portalmitarbeiter.com/api/public/applications";

export function withLandingConnectionDefaults<T extends {
  landing_domain: string;
  api_endpoint: string;
  portal_url: string;
  flow_type: string;
}>(branding: T): T {
  return {
    ...branding,
    api_endpoint: LANDING_APPLICATIONS_ENDPOINT,
    portal_url: branding.flow_type === "fast"
      ? landingPortalUrl(branding.landing_domain)
      : branding.portal_url,
  };
}

export function landingPortalUrl(landingDomain: string): string {
  const value = landingDomain.trim();
  if (!value) return "";

  try {
    const url = new URL(/^https?:\/\//i.test(value) ? value : `https://${value}`);
    const hostname = url.hostname.toLowerCase().replace(/^www\./, "");
    return hostname ? `https://portal.${hostname}` : "";
  } catch {
    return "";
  }
}
