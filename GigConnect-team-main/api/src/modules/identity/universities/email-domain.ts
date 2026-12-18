/**
 * True when the email's domain is one of `domains` or a subdomain of one
 * (sd.taylors.edu.my matches taylors.edu.my; evil-taylors.edu.my does not).
 */
export function emailMatchesDomains(email: string, domains: readonly string[]): boolean {
  const at = email.lastIndexOf('@');
  if (at < 1) return false;
  const host = email.slice(at + 1).toLowerCase();
  return domains.some((d) => {
    const domain = d.toLowerCase();
    return host === domain || host.endsWith(`.${domain}`);
  });
}
