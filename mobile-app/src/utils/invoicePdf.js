import { Platform } from 'react-native';
import { Asset } from 'expo-asset';
import * as FileSystem from 'expo-file-system';
import * as Print from 'expo-print';
import * as Sharing from 'expo-sharing';
import { fmtFCFA } from '../constants';

function escapeHtml(str) {
  return String(str ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function fmtDate(val) {
  if (!val) return new Date().toLocaleString('fr-FR');
  const d = new Date(val);
  return Number.isNaN(d.getTime()) ? String(val) : d.toLocaleString('fr-FR');
}

async function getLogoSrc() {
  try {
    const asset = Asset.fromModule(require('../../assets/logo.png'));
    await asset.downloadAsync();
    if (Platform.OS === 'web') {
      return asset.uri;
    }
    const localUri = asset.localUri || asset.uri;
    if (localUri) {
      const b64 = await FileSystem.readAsStringAsync(localUri, {
        encoding: FileSystem.EncodingType.Base64,
      });
      return `data:image/png;base64,${b64}`;
    }
  } catch {
    // Graceful fallback without logo if asset read fails
  }
  return '';
}

/**
 * HTML de la facture PDF.
 */
export function buildInvoiceHtml(invoice, logoSrc = '') {
  const orderId = invoice?.salesOrderID ?? '';
  const invoiceNum = `#FAC-${orderId}`;
  const dateStr = fmtDate(invoice?.orderDate || invoice?.date);
  const customerName = (invoice?.customerName || '').trim();
  const phone = (invoice?.phone || '').trim();
  const address = (invoice?.address || '').trim();
  const items = Array.isArray(invoice?.items) ? invoice.items : [];
  const notes = (invoice?.notes || '').trim();

  const subtotal = Number(
    invoice?.subtotal ??
      items.reduce(
        (s, it) => s + Number(it.totalPrice ?? Number(it.quantity || 0) * Number(it.unitPrice || 0)),
        0
      )
  );
  const discount = Number(invoice?.discount || 0);
  const totalAmount = Number(invoice?.totalAmount ?? Math.max(0, subtotal - discount));
  const paymentStatus = invoice?.paymentStatus || invoice?.status || 'Paid';
  const statusLabel = paymentStatus === 'Paid' || paymentStatus === 'Completed' ? 'Payée' : paymentStatus;

  const rowsHtml = items
    .map((it) => {
      const qty = Number(it.quantity || 0);
      const unitPrice = Number(it.unitPrice || 0);
      const lineTotal = Number(it.totalPrice ?? qty * unitPrice);
      return `
        <tr>
          <td>${escapeHtml(it.itemName)}</td>
          <td>${escapeHtml(it.unit || '-')}</td>
          <td class="num">${qty}</td>
          <td class="num">${escapeHtml(fmtFCFA(unitPrice))}</td>
          <td class="num bold">${escapeHtml(fmtFCFA(lineTotal))}</td>
        </tr>
      `;
    })
    .join('');

  return `
    <!DOCTYPE html>
    <html lang="fr">
    <head>
      <meta charset="utf-8" />
      <style>
        body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; color: #0F172A; margin: 0; padding: 28px; font-size: 13px; }
        .header { display: flex; justify-content: space-between; align-items: flex-start; border-bottom: 2px solid #0F2942; padding-bottom: 16px; margin-bottom: 20px; }
        .brand { display: flex; align-items: center; gap: 14px; }
        .logo { width: 84px; height: 54px; object-fit: contain; }
        .company { font-size: 20px; font-weight: 800; color: #0F2942; margin: 0; }
        .sub { color: #475569; margin: 2px 0; font-size: 12px; }
        .meta { text-align: right; }
        .inv-num { font-size: 18px; font-weight: 800; color: #0F2942; }
        .customer-box { background: #F8FAFC; border: 1px solid #CBD5E1; border-radius: 6px; padding: 12px 14px; margin-bottom: 18px; }
        .section-title { font-size: 11px; font-weight: 700; text-transform: uppercase; color: #64748B; letter-spacing: 0.6px; margin-bottom: 6px; }
        table { width: 100%; border-collapse: collapse; margin-bottom: 18px; }
        th { background: #0F2942; color: #FFFFFF; text-align: left; padding: 9px 10px; font-size: 11px; text-transform: uppercase; }
        td { border-bottom: 1px solid #E6E8EA; padding: 9px 10px; }
        .num { text-align: right; font-variant-numeric: tabular-nums; }
        .bold { font-weight: 700; }
        .summary { width: 280px; margin-left: auto; border: 1px solid #CBD5E1; border-radius: 6px; padding: 12px; background: #F8FAFC; }
        .sum-row { display: flex; justify-content: space-between; margin-bottom: 6px; }
        .sum-total { border-top: 2px solid #0F2942; padding-top: 8px; margin-top: 8px; font-size: 16px; font-weight: 800; color: #059669; }
        .status-badge { display: inline-block; padding: 3px 10px; border-radius: 12px; background: #ECFDF5; color: #059669; font-weight: 700; font-size: 11px; }
        .footer { margin-top: 28px; padding-top: 14px; border-top: 1px solid #CBD5E1; text-align: center; color: #64748B; font-size: 11px; }
        .notes { margin-top: 16px; padding: 10px 12px; border: 1px dashed #CBD5E1; border-radius: 6px; font-size: 12px; color: #334155; }
      </style>
    </head>
    <body>
      <div class="header">
        <div class="brand">
          ${logoSrc ? `<img class="logo" src="${logoSrc}" alt="KECLA SARL" />` : ''}
          <div>
            <h1 class="company">KECLA SARL</h1>
            <p class="sub">${escapeHtml(invoice?.locationName || 'Dépôt de boissons')}</p>
            <p class="sub">${escapeHtml(invoice?.locationAddress || 'Jouvence, Yaoundé, Cameroun')}</p>
            ${invoice?.locationPhone ? `<p class="sub">Tél. ${escapeHtml(invoice.locationPhone)}</p>` : ''}
          </div>
        </div>
        <div class="meta">
          <div class="inv-num">FACTURE ${escapeHtml(invoiceNum)}</div>
          <div class="sub">Date : ${escapeHtml(dateStr)}</div>
          ${invoice?.invoiceID ? `<div class="sub">Réf. interne : INV-${escapeHtml(invoice.invoiceID)}</div>` : ''}
        </div>
      </div>

      ${
        customerName || phone || address
          ? `<div class="customer-box">
              <div class="section-title">Informations Client</div>
              ${customerName ? `<div><strong>Client :</strong> ${escapeHtml(customerName)}</div>` : ''}
              ${phone ? `<div><strong>Téléphone :</strong> ${escapeHtml(phone)}</div>` : ''}
              ${address ? `<div><strong>Adresse :</strong> ${escapeHtml(address)}</div>` : ''}
            </div>`
          : ''
      }

      <table>
        <thead>
          <tr>
            <th>Produit</th>
            <th>Format / Conditionnement</th>
            <th class="num">Qté</th>
            <th class="num">Prix Unitaire</th>
            <th class="num">Total Ligne</th>
          </tr>
        </thead>
        <tbody>
          ${rowsHtml}
        </tbody>
      </table>

      <div class="summary">
        <div class="sum-row">
          <span>Sous-total</span>
          <span class="num">${escapeHtml(fmtFCFA(subtotal))}</span>
        </div>
        ${
          discount > 0
            ? `<div class="sum-row">
                <span>Remise</span>
                <span class="num">- ${escapeHtml(fmtFCFA(discount))}</span>
              </div>`
            : ''
        }
        <div class="sum-row">
          <span>Statut de paiement</span>
          <span class="status-badge">${escapeHtml(statusLabel)}</span>
        </div>
        <div class="sum-row sum-total">
          <span>TOTAL</span>
          <span class="num">${escapeHtml(fmtFCFA(totalAmount))}</span>
        </div>
      </div>

      ${
        notes
          ? `<div class="notes"><strong>Notes :</strong> ${escapeHtml(notes).replace(/\n/g, '<br />')}</div>`
          : ''
      }

      <div class="footer">
        <p><strong>Merci pour votre confiance !</strong></p>
        <p>KECLA SARL • Dépôt de boissons • Jouvence, Yaoundé, Cameroun</p>
      </div>
    </body>
    </html>
  `;
}

/**
 * Imprimer la facture.
 */
export async function printInvoicePdf(invoice) {
  const logoSrc = await getLogoSrc();
  const html = buildInvoiceHtml(invoice, logoSrc);
  await Print.printAsync({ html });
}

/**
 * Generate a PDF file and share/download it.
 */
export async function downloadAndShareInvoicePdf(invoice) {
  const logoSrc = await getLogoSrc();
  const html = buildInvoiceHtml(invoice, logoSrc);

  if (Platform.OS === 'web') {
    await Print.printAsync({ html });
    return { platform: 'web' };
  }

  const { uri } = await Print.printToFileAsync({ html });
  const canShare = await Sharing.isAvailableAsync();
  if (canShare) {
    await Sharing.shareAsync(uri, {
      mimeType: 'application/pdf',
      dialogTitle: `Facture #FAC-${invoice?.salesOrderID || ''}`,
      UTI: 'com.adobe.pdf',
    });
  }
  return { uri, platform: Platform.OS };
}
