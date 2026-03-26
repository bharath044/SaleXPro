const { sequelize } = require('../../config/database');
const { generateInvoicePDF } = require('../../utils/pdf.util');
const { sendEmail } = require('../../utils/email.util');
const { v4: uuidv4 } = require('uuid');

// Get all invoices (branch-filtered)
const getInvoices = async (req, res) => {
  try {
    const { status, from_date, to_date, customer_id } = req.query;
    let where = 'WHERE 1=1';
    const params = [];

    if (req.branchId) { where += ' AND i.branch_id = ?'; params.push(req.branchId); }
    if (status) { where += ' AND i.status = ?'; params.push(status); }
    if (customer_id) { where += ' AND i.customer_id = ?'; params.push(customer_id); }
    if (from_date) { where += ' AND DATE(i.invoice_date) >= ?'; params.push(from_date); }
    if (to_date) { where += ' AND DATE(i.invoice_date) <= ?'; params.push(to_date); }

    const [rows] = await sequelize.query(`
      SELECT i.*, c.name as customer_name, c.phone as customer_phone,
             b.name as branch_name
      FROM invoices i
      JOIN customers c ON i.customer_id = c.id
      JOIN branches b ON i.branch_id = b.id
      ${where}
      ORDER BY i.invoice_date DESC
      LIMIT 100
    `, { replacements: params });

    return res.json(rows);
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
};

// Create invoice
const createInvoice = async (req, res) => {
  try {
    const {
      customer_id, subscriber_id, amount, due_date, notes, items,
    } = req.body;
    const branchId = req.branchId || req.user.branch_id;

    // Auto-generate invoice number
    const invoiceNumber = `INV-${Date.now().toString().slice(-8)}`;

    const [result] = await sequelize.query(`
      INSERT INTO invoices
        (branch_id, customer_id, subscriber_id, invoice_number,
         invoice_date, due_date, amount, status, notes, created_by)
      VALUES (?, ?, ?, ?, CURDATE(), ?, ?, 'pending', ?, ?)
    `, {
      replacements: [branchId, customer_id, subscriber_id || null,
        invoiceNumber, due_date || null, amount, notes || null, req.user.id],
    });

    return res.status(201).json({
      message: 'Invoice created',
      invoice_id: result,
      invoice_number: invoiceNumber,
    });
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
};

// Record payment
const recordPayment = async (req, res) => {
  try {
    const { id } = req.params;
    const { paid_amount, payment_method, payment_date } = req.body;

    const [invoices] = await sequelize.query(
      'SELECT * FROM invoices WHERE id = ?', { replacements: [id] }
    );
    const invoice = invoices[0];
    if (!invoice) return res.status(404).json({ error: 'Invoice not found' });

    const totalPaid = Number(invoice.paid_amount) + Number(paid_amount);
    const newStatus = totalPaid >= Number(invoice.amount) ? 'paid'
      : totalPaid > 0 ? 'partial' : 'pending';

    await sequelize.query(`
      UPDATE invoices
      SET paid_amount = ?, status = ?, payment_method = ?, payment_date = ?
      WHERE id = ?
    `, { replacements: [totalPaid, newStatus, payment_method, payment_date || null, id] });

    return res.json({ message: 'Payment recorded', status: newStatus, total_paid: totalPaid });
  } catch (err) {
    return res.status(500).json({ error: 'Server error' });
  }
};

// Download invoice as PDF
const downloadInvoicePDF = async (req, res) => {
  try {
    const { id } = req.params;
    const [invoices] = await sequelize.query(`
      SELECT i.*, c.name as customer_name, c.phone as customer_phone,
             c.email as customer_email, c.address as customer_address,
             b.name as branch_name, b.branch_code
      FROM invoices i
      JOIN customers c ON i.customer_id = c.id
      JOIN branches b ON i.branch_id = b.id
      WHERE i.id = ?
    `, { replacements: [id] });

    const invoice = invoices[0];
    if (!invoice) return res.status(404).json({ error: 'Invoice not found' });

    const pdfBuffer = await generateInvoicePDF(invoice);

    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition',
      `attachment; filename="${invoice.invoice_number}.pdf"`);
    return res.send(pdfBuffer);
  } catch (err) {
    console.error('PDF error:', err);
    return res.status(500).json({ error: 'Failed to generate PDF' });
  }
};

// Email invoice to customer
const emailInvoice = async (req, res) => {
  try {
    const { id } = req.params;
    const [invoices] = await sequelize.query(`
      SELECT i.*, c.name as customer_name, c.email as customer_email,
             b.name as branch_name, b.branch_code
      FROM invoices i
      JOIN customers c ON i.customer_id = c.id
      JOIN branches b ON i.branch_id = b.id
      WHERE i.id = ?
    `, { replacements: [id] });

    const invoice = invoices[0];
    if (!invoice) return res.status(404).json({ error: 'Invoice not found' });
    if (!invoice.customer_email) return res.status(400).json({ error: 'Customer has no email' });

    const pdfBuffer = await generateInvoicePDF(invoice);

    await sendEmail({
      to: invoice.customer_email,
      subject: `Invoice ${invoice.invoice_number} — ${invoice.branch_name}`,
      html: `
        <p>Dear ${invoice.customer_name},</p>
        <p>Please find your invoice <strong>${invoice.invoice_number}</strong> attached.</p>
        <p><strong>Amount Due: ₹${Number(invoice.amount).toLocaleString('en-IN')}</strong></p>
        ${invoice.due_date ? `<p>Due Date: ${new Date(invoice.due_date).toLocaleDateString('en-IN')}</p>` : ''}
        <p>Branch: ${invoice.branch_name}</p>
        <br><p>Thank you for your business!</p>
      `,
      attachments: [{
        filename: `${invoice.invoice_number}.pdf`,
        content: pdfBuffer,
        contentType: 'application/pdf',
      }],
    });

    return res.json({ message: 'Invoice emailed successfully' });
  } catch (err) {
    return res.status(500).json({ error: 'Failed to send email' });
  }
};

module.exports = { getInvoices, createInvoice, recordPayment, downloadInvoicePDF, emailInvoice };
