import { Platform } from 'react-native';
import * as XLSX from 'xlsx';
import * as FileSystem from 'expo-file-system';
import * as Sharing from 'expo-sharing';

const FCFA_FMT = '#,##0 "FCFA"';

function fmtDateTime(val) {
  if (!val) return '';
  const d = new Date(val);
  if (Number.isNaN(d.getTime())) return String(val);
  return d.toLocaleString('fr-FR', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
  });
}

function applySheetFormatting(ws, headers, rows, currencyColIndices = []) {
  const headerRowIdx = 3; // 0-indexed Row 4
  const lastCol = XLSX.utils.encode_col(Math.max(0, headers.length - 1));
  const lastRow = headerRowIdx + rows.length + 1;

  ws['!autofilter'] = { ref: `A4:${lastCol}${Math.max(4, lastRow)}` };
  ws['!views'] = [{ state: 'frozen', ySplit: 4 }];

  // Apply FCFA number format to currency columns
  for (let r = 0; r < rows.length; r++) {
    for (const cIdx of currencyColIndices) {
      const ref = XLSX.utils.encode_cell({ r: headerRowIdx + 1 + r, c: cIdx });
      if (ws[ref] && typeof ws[ref].v === 'number') {
        ws[ref].z = FCFA_FMT;
      }
    }
  }

  // Compute column widths
  ws['!cols'] = headers.map((h, idx) => {
    let maxLen = String(h).length;
    for (const row of rows) {
      const cellVal = row[idx] == null ? '' : String(row[idx]);
      if (cellVal.length > maxLen) maxLen = cellVal.length;
    }
    return { wch: Math.min(Math.max(maxLen + 4, 12), 45) };
  });
}

function makeSheet(title, filterSummary, headers, rows, currencyColIndices = []) {
  const exportStamp = `Exporté le ${fmtDateTime(new Date())} | ${filterSummary}`;
  const aoa = [
    [`KECLA SARL — ${title}`],
    [exportStamp],
    [],
    headers,
    ...rows,
  ];
  const ws = XLSX.utils.aoa_to_sheet(aoa);
  applySheetFormatting(ws, headers, rows, currencyColIndices);
  return ws;
}

function buildCatalogueSheet(data, filterSummary) {
  const headers = ['ID Produit', 'Nom du produit', 'Catégorie', 'Conditionnement', 'Prix de vente (FCFA)'];
  const rows = (data.catalogue || []).map((c) => [
    c.itemID,
    c.itemName,
    c.categoryName,
    c.unit,
    Number(c.unitPrice || 0),
  ]);
  return makeSheet('Catalogue Produits', filterSummary, headers, rows, [4]);
}

function buildInventorySheet(data, filterSummary) {
  const headers = ['Produit', 'Catégorie', 'Quantité disponible', 'Conditionnement', 'Seuil alerte', 'Statut'];
  const list = data.inventory || [];
  const rows = list.map((it) => [
    it.itemName,
    it.categoryName,
    Number(it.currentStock || 0),
    it.unit,
    Number(it.reorderLevel || 0),
    it.status,
  ]);
  const totalQty = list.reduce((s, it) => s + Number(it.currentStock || 0), 0);
  if (rows.length > 0) {
    rows.push(['TOTAL UNITÉS', '', totalQty, '', '', '']);
  }
  return makeSheet('Inventaire Actuel', filterSummary, headers, rows);
}

function buildMovementsSheet(data, filterSummary) {
  const headers = [
    'Date & Heure',
    'Produit',
    'Type',
    'Quantité',
    'Stock précédent',
    'Stock résultant',
    'Motif',
    'Utilisateur',
  ];
  const rows = (data.movements || []).map((m) => [
    fmtDateTime(m.movementDate),
    m.itemName,
    m.movementType,
    Number(m.quantity || 0),
    Number(m.previousStock || 0),
    Number(m.resultingStock || 0),
    m.reason,
    m.movedBy || '-',
  ]);
  return makeSheet('Historique des Mouvements de Stock', filterSummary, headers, rows);
}

function buildSalesSheet(data, filterSummary) {
  const headers = [
    'N° Facture',
    'Date',
    'Client',
    'Produits',
    'Quantités',
    'Sous-total (FCFA)',
    'Remise (FCFA)',
    'Montant Total (FCFA)',
    'Statut Paiement',
  ];
  const list = data.sales || [];
  const rows = list.map((s) => [
    `#FAC-${s.salesOrderID}`,
    fmtDateTime(s.orderDate),
    s.customerName,
    s.productsText,
    Number(s.totalQuantity || 0),
    Number(s.subtotal || 0),
    Number(s.discount || 0),
    Number(s.totalAmount || 0),
    s.paymentStatus,
  ]);
  if (rows.length > 0) {
    const subSum = list.reduce((acc, s) => acc + Number(s.subtotal || 0), 0);
    const discSum = list.reduce((acc, s) => acc + Number(s.discount || 0), 0);
    const totSum = list.reduce((acc, s) => acc + Number(s.totalAmount || 0), 0);
    const qtySum = list.reduce((acc, s) => acc + Number(s.totalQuantity || 0), 0);
    rows.push(['TOTAL', '', '', '', qtySum, subSum, discSum, totSum, '']);
  }
  return makeSheet('Historique des Ventes', filterSummary, headers, rows, [5, 6, 7]);
}

function buildRevenueSummarySheet(data, filterSummary) {
  const rev = data.revenueSummary || {
    totalRevenue: 0,
    salesCount: 0,
    dateRange: { startDate: 'Toutes', endDate: 'Toutes' },
    byDay: [],
    byProduct: [],
    byCategory: [],
  };

  const rows = [
    ['RÉSUMÉ GLOBAL', '', ''],
    ['Période', `${rev.dateRange.startDate} → ${rev.dateRange.endDate}`, ''],
    ['Nombre de ventes', Number(rev.salesCount || 0), ''],
    ['Chiffre d’affaires total', Number(rev.totalRevenue || 0), ''],
    [],
    ['VENTES PAR JOUR', 'Nb Ventes', 'Chiffre d’affaires (FCFA)'],
    ...(rev.byDay || []).map((d) => [d.date, Number(d.salesCount || 0), Number(d.revenue || 0)]),
    [],
    ['VENTES PAR PRODUIT', 'Quantité vendue', 'Chiffre d’affaires (FCFA)'],
    ...(rev.byProduct || []).map((p) => [`${p.itemName} (${p.unit})`, Number(p.quantity || 0), Number(p.revenue || 0)]),
    [],
    ['VENTES PAR CATÉGORIE', 'Quantité vendue', 'Chiffre d’affaires (FCFA)'],
    ...(rev.byCategory || []).map((c) => [c.categoryName, Number(c.quantity || 0), Number(c.revenue || 0)]),
  ];

  const headers = ['Indicateur / Libellé', 'Volume / Détail', 'Montant (FCFA)'];
  return makeSheet('Résumé des Revenus', filterSummary, headers, rows, [1, 2]);
}

/**
 * Build an XLSX workbook for a single dataset or the complete 5-sheet workbook.
 * @param {object} data - Response payload from GET /api/exports/data
 * @param {'all'|'catalogue'|'inventory'|'movements'|'sales'|'summary'} exportType
 * @param {string} filterSummary
 */
export function buildExcelWorkbook(data, exportType = 'all', filterSummary = 'Toutes les données') {
  const wb = XLSX.utils.book_new();

  if (exportType === 'all' || exportType === 'catalogue') {
    XLSX.utils.book_append_sheet(wb, buildCatalogueSheet(data, filterSummary), 'Catalogue');
  }
  if (exportType === 'all' || exportType === 'inventory') {
    XLSX.utils.book_append_sheet(wb, buildInventorySheet(data, filterSummary), 'Inventaire');
  }
  if (exportType === 'all' || exportType === 'movements') {
    XLSX.utils.book_append_sheet(wb, buildMovementsSheet(data, filterSummary), 'Mouvements Stock');
  }
  if (exportType === 'all' || exportType === 'sales') {
    XLSX.utils.book_append_sheet(wb, buildSalesSheet(data, filterSummary), 'Historique Ventes');
  }
  if (exportType === 'all' || exportType === 'summary') {
    XLSX.utils.book_append_sheet(wb, buildRevenueSummarySheet(data, filterSummary), 'Résumé Revenus');
  }

  return wb;
}

/**
 * Generate and download (Web) or share/save (iOS/Android) the Excel .xlsx file.
 */
export async function exportAndShareExcel(data, exportType = 'all', filterSummary = 'Toutes les données') {
  const wb = buildExcelWorkbook(data, exportType, filterSummary);
  const stamp = new Date().toISOString().slice(0, 10);
  const filename = `KeclaSARL_${exportType}_${stamp}.xlsx`;

  if (Platform.OS === 'web') {
    XLSX.writeFile(wb, filename);
    return { filename, platform: 'web' };
  }

  const base64 = XLSX.write(wb, { type: 'base64', bookType: 'xlsx' });
  const fileUri = `${FileSystem.documentDirectory}${filename}`;
  await FileSystem.writeAsStringAsync(fileUri, base64, {
    encoding: FileSystem.EncodingType.Base64,
  });

  const canShare = await Sharing.isAvailableAsync();
  if (canShare) {
    await Sharing.shareAsync(fileUri, {
      mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      dialogTitle: 'Exporter les données KECLA SARL',
      UTI: 'com.microsoft.excel.xlsx',
    });
  }
  return { filename, fileUri, platform: Platform.OS };
}
