const PDFDocument = require('pdfkit');
const fs = require('fs');
const path = require('path');

/**
 * Generate a professional invoice PDF
 * @param {Object} invoice - Invoice data from DB
 * @returns {Promise<Buffer>} - PDF as buffer
 */
const generateInvoicePDF = (invoice) => {
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument({ margin: 50, size: 'A4' });
    const buffers = [];

    doc.on('data', (chunk) => buffers.push(chunk));
    doc.on('end', () => resolve(Buffer.concat(buffers)));
    doc.on('error', reject);

    const primaryColor = '#1A3C6B';
    const accentColor = '#27AE60';
    const grayColor = '#6B7E95';
    const lightGray = '#F5F7FA';
    const pageWidth = doc.page.width - 100; // content width

    // ── Header Block ──────────────────────────────────────────
    doc.rect(0, 0, doc.page.width, 120).fill(primaryColor);

    doc.fillColor('#FFFFFF').fontSize(24).font('Helvetica-Bold')
      .text('INVOICE', 50, 30);

    doc.fontSize(10).font('Helvetica')
      .text(invoice.company_name || 'Your Company Name', 50, 60)
      .text(invoice.company_address || 'Company Address', 50, 75)
      .text(invoice.company_phone || '', 50, 90);

    doc.fillColor('#FFFFFF').fontSize(11).font('Helvetica-Bold')
      .text(`Invoice #: ${invoice.invoice_number}`, 350, 30)
      .text(`Date: ${_formatDate(invoice.invoice_date)}`, 350, 48)
      .text(`Due: ${_formatDate(invoice.due_date)}`, 350, 66);

    const statusColor = invoice.status === 'paid' ? accentColor : '#F39C12';
    doc.roundedRect(350, 82, 90, 22, 5).fill(statusColor);
    doc.fillColor('#FFFFFF').fontSize(10).font('Helvetica-Bold')
      .text(invoice.status.toUpperCase(), 358, 88, { width: 74, align: 'center' });

    doc.moveDown(4);

    // ── Bill To / Branch ──────────────────────────────────────
    const detailY = 145;
    doc.fillColor(primaryColor).fontSize(10).font('Helvetica-Bold')
      .text('BILL TO:', 50, detailY);
    doc.fillColor('#1C2D3F').font('Helvetica').fontSize(11)
      .text(invoice.customer_name, 50, detailY + 16)
      .text(invoice.customer_phone || '', 50, detailY + 30)
      .text(invoice.customer_email || '', 50, detailY + 44)
      .text(invoice.customer_address || '', 50, detailY + 58);

    doc.fillColor(primaryColor).fontSize(10).font('Helvetica-Bold')
      .text('BRANCH:', 350, detailY);
    doc.fillColor('#1C2D3F').font('Helvetica').fontSize(11)
      .text(invoice.branch_name || '', 350, detailY + 16)
      .text(`Branch Code: ${invoice.branch_code || ''}`, 350, detailY + 30);

    // ── Items Table ───────────────────────────────────────────
    const tableTop = detailY + 100;
    doc.rect(50, tableTop, pageWidth, 28).fill(primaryColor);

    const cols = { desc: 50, qty: 290, rate: 360, amount: 440 };
    doc.fillColor('#FFFFFF').fontSize(10).font('Helvetica-Bold')
      .text('Description', cols.desc + 8, tableTop + 8)
      .text('Qty', cols.qty, tableTop + 8)
      .text('Rate', cols.rate, tableTop + 8)
      .text('Amount', cols.amount, tableTop + 8);

    const items = invoice.items || [{
      description: invoice.plan_name || invoice.product_name || 'Service Charges',
      quantity: 1,
      rate: invoice.amount,
      amount: invoice.amount,
    }];

    let rowY = tableTop + 28;
    items.forEach((item, i) => {
      if (i % 2 === 0) {
        doc.rect(50, rowY, pageWidth, 24).fill(lightGray);
      }
      doc.fillColor('#1C2D3F').fontSize(10).font('Helvetica')
        .text(item.description, cols.desc + 8, rowY + 7, { width: 230 })
        .text(String(item.quantity), cols.qty, rowY + 7)
        .text(`₹${_fmt(item.rate)}`, cols.rate, rowY + 7)
        .text(`₹${_fmt(item.amount)}`, cols.amount, rowY + 7);
      rowY += 24;
    });

    // ── Totals ────────────────────────────────────────────────
    rowY += 10;
    doc.moveTo(50, rowY).lineTo(50 + pageWidth, rowY)
      .strokeColor(primaryColor).lineWidth(0.5).stroke();
    rowY += 10;

    const totalX = 360;
    const valueX = 440;

    const _row = (label, value, bold = false, color = '#1C2D3F') => {
      doc.fillColor(color).fontSize(10)
        .font(bold ? 'Helvetica-Bold' : 'Helvetica')
        .text(label, totalX, rowY)
        .text(value, valueX, rowY);
      rowY += 18;
    };

    _row('Subtotal:', `₹${_fmt(invoice.amount)}`);
    if (invoice.tax_amount) _row('GST (18%):', `₹${_fmt(invoice.tax_amount)}`);
    if (invoice.discount) _row('Discount:', `-₹${_fmt(invoice.discount)}`, false, '#E74C3C');

    rowY += 4;
    doc.rect(totalX - 8, rowY - 4, pageWidth - totalX + 58, 26).fill(primaryColor);
    doc.fillColor('#FFFFFF').fontSize(12).font('Helvetica-Bold')
      .text('TOTAL:', totalX, rowY + 6)
      .text(`₹${_fmt(invoice.final_amount || invoice.amount)}`, valueX, rowY + 6);
    rowY += 34;

    if (invoice.paid_amount > 0) {
      doc.fillColor(accentColor).fontSize(10).font('Helvetica-Bold')
        .text(`Paid: ₹${_fmt(invoice.paid_amount)}`, totalX, rowY)
        .text(`Balance: ₹${_fmt(invoice.amount - invoice.paid_amount)}`, valueX, rowY);
    }

    // ── Payment Methods ───────────────────────────────────────
    rowY += 40;
    doc.fillColor(primaryColor).fontSize(10).font('Helvetica-Bold')
      .text('Payment Methods:', 50, rowY);
    doc.fillColor(grayColor).font('Helvetica').fontSize(9)
      .text('UPI  •  Bank Transfer  •  Cash  •  Cheque', 50, rowY + 14);
    if (invoice.upi_id) {
      doc.text(`UPI ID: ${invoice.upi_id}`, 50, rowY + 26);
    }

    // ── Footer ────────────────────────────────────────────────
    const footerY = doc.page.height - 60;
    doc.rect(0, footerY, doc.page.width, 60).fill(primaryColor);
    doc.fillColor('#FFFFFF').fontSize(9).font('Helvetica')
      .text('Thank you for your business!', 50, footerY + 12, { align: 'center', width: pageWidth })
      .text(`Generated on ${new Date().toLocaleDateString('en-IN')}`, 50, footerY + 28,
        { align: 'center', width: pageWidth });

    doc.end();
  });
};

/**
 * Generate a weekly performance report PDF
 */
const generateWeeklyReportPDF = (reportData) => {
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument({ margin: 50, size: 'A4' });
    const buffers = [];

    doc.on('data', (chunk) => buffers.push(chunk));
    doc.on('end', () => resolve(Buffer.concat(buffers)));
    doc.on('error', reject);

    const primaryColor = '#1A3C6B';
    const pageWidth = doc.page.width - 100;

    // Header
    doc.rect(0, 0, doc.page.width, 100).fill(primaryColor);
    doc.fillColor('#FFFFFF').fontSize(20).font('Helvetica-Bold')
      .text('Weekly Performance Report', 50, 25);
    doc.fontSize(11).font('Helvetica')
      .text(`Branch: ${reportData.branch_name}`, 50, 55)
      .text(`Period: ${reportData.period}`, 50, 72);

    doc.moveDown(4);

    // KPI Summary
    const kpis = [
      { label: 'Total Revenue', value: `₹${_fmt(reportData.total_revenue)}` },
      { label: 'Tickets Resolved', value: String(reportData.tickets_resolved) },
      { label: 'Leads Converted', value: String(reportData.leads_converted) },
      { label: 'Avg Rating', value: `${reportData.avg_rating}/5 ⭐` },
    ];

    let kpiY = 130;
    const kpiW = (pageWidth - 30) / 4;
    kpis.forEach((kpi, i) => {
      const kpiX = 50 + i * (kpiW + 10);
      doc.rect(kpiX, kpiY, kpiW, 60).fill('#F0F4F8').stroke('#E0E7EF');
      doc.fillColor(primaryColor).fontSize(18).font('Helvetica-Bold')
        .text(kpi.value, kpiX + 8, kpiY + 10, { width: kpiW - 16, align: 'center' });
      doc.fillColor('#6B7E95').fontSize(9).font('Helvetica')
        .text(kpi.label, kpiX + 8, kpiY + 38, { width: kpiW - 16, align: 'center' });
    });

    // Top Employees table
    let tableY = kpiY + 80;
    doc.fillColor(primaryColor).fontSize(12).font('Helvetica-Bold')
      .text('Top Employees', 50, tableY);
    tableY += 20;

    doc.rect(50, tableY, pageWidth, 24).fill(primaryColor);
    doc.fillColor('#FFFFFF').fontSize(10).font('Helvetica-Bold')
      .text('Employee', 60, tableY + 7)
      .text('Role', 220, tableY + 7)
      .text('Revenue', 320, tableY + 7)
      .text('Tickets', 400, tableY + 7)
      .text('Rating', 460, tableY + 7);
    tableY += 24;

    (reportData.top_employees || []).forEach((emp, i) => {
      if (i % 2 === 0) doc.rect(50, tableY, pageWidth, 22).fill('#F5F7FA');
      doc.fillColor('#1C2D3F').fontSize(10).font('Helvetica')
        .text(emp.name, 60, tableY + 6)
        .text(emp.role, 220, tableY + 6)
        .text(`₹${_fmt(emp.revenue)}`, 320, tableY + 6)
        .text(String(emp.tickets), 400, tableY + 6)
        .text(`${emp.rating}/5`, 460, tableY + 6);
      tableY += 22;
    });

    // Poor Feedback Alerts
    if (reportData.poor_feedback?.length > 0) {
      tableY += 20;
      doc.rect(50, tableY, pageWidth, 28).fill('#FEF0E7');
      doc.fillColor('#E74C3C').fontSize(11).font('Helvetica-Bold')
        .text('⚠️  Poor Feedback Alerts', 60, tableY + 8);
      tableY += 28;
      reportData.poor_feedback.forEach((f) => {
        doc.fillColor('#1C2D3F').fontSize(10).font('Helvetica')
          .text(`• ${f.customer_name} — ${f.rating}/5 — ${f.comments}`, 60, tableY);
        tableY += 16;
      });
    }

    doc.end();
  });
};

const _formatDate = (dateStr) => {
  if (!dateStr) return 'N/A';
  return new Date(dateStr).toLocaleDateString('en-IN', {
    day: '2-digit', month: 'short', year: 'numeric',
  });
};

const _fmt = (n) => {
  if (!n) return '0';
  return Number(n).toLocaleString('en-IN');
};

module.exports = { generateInvoicePDF, generateWeeklyReportPDF };
