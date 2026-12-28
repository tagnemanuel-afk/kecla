/**
 * Lit un montant ou une quantité saisi(e) à la main : « 9 000 », « 9 000 », « 1500,5 ».
 * Retourne NaN si la saisie n'est pas un nombre.
 */
export function parseAmount(value) {
  if (typeof value === 'number') return value;
  const cleaned = String(value ?? '')
    .replace(/[\s\u00A0\u202F]/g, '')
    .replace(',', '.');
  if (cleaned === '') return NaN;
  return /^\d+(\.\d+)?$/.test(cleaned) ? Number(cleaned) : NaN;
}

/** Ne garde que les chiffres et les espaces pendant la saisie d'un nombre entier. */
export function keepDigits(value) {
  return String(value ?? '').replace(/[^\d\s]/g, '');
}
