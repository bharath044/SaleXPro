const cron = require('node-cron');
const { sequelize } = require('../config/database');
const { sendEmail } = require('../utils/email.util');
const { generateWeeklyReportPDF } = require('../utils/pdf.util');

/**
 * Weekly Performance Report Generator
 * Runs every Monday at 8:00 AM — sends branch-wise PDF report to managers.
 */
cron.schedule('0 8 * * 1', async () => {
  console.log('📧 Generating weekly performance reports...');
  try {
    // Get all active branches
    const [branches] = await sequelize.query(
      "SELECT * FROM branches WHERE status = 'active'"
    );

    for (const branch of branches) {
      const reportData = await buildBranchReport(branch.id, branch.name);
      const pdfBuffer = await generateWeeklyReportPDF(reportData);

      // Get branch manager email
      const [managers] = await sequelize.query(
        `SELECT email, name FROM employees
         WHERE branch_id = ? AND role = 'branch_manager' AND status = 'active'
         LIMIT 1`,
        { replacements: [branch.id] }
      );

      // Also send to super admins
      const [admins] = await sequelize.query(
        `SELECT email FROM employees WHERE role = 'super_admin' AND status = 'active'`
      );

      const recipients = [
        ...managers.map((m) => m.email),
        ...admins.map((a) => a.email),
      ].filter(Boolean);

      if (recipients.length === 0) continue;

      const { periodLabel } = getPeriodRange();

      await sendEmail({
        to: recipients.join(','),
        subject: `📊 Weekly Report — ${branch.name} — ${periodLabel}`,
        html: buildEmailHtml(reportData),
        attachments: [{
          filename: `Weekly_Report_${branch.name.replace(/\s/g, '_')}_${periodLabel}.pdf`,
          content: pdfBuffer,
          contentType: 'application/pdf',
        }],
      });

      console.log(`✅ Report sent for branch: ${branch.name}`);
    }
  } catch (err) {
    console.error('❌ Weekly report error:', err);
  }
});

async function buildBranchReport(branchId, branchName) {
  const { from, to, periodLabel } = getPeriodRange();

  // Revenue
  const [[revenue]] = await sequelize.query(`
    SELECT COALESCE(SUM(final_amount), 0) as total
    FROM orders
    WHERE branch_id = ? AND DATE(order_date) BETWEEN ? AND ?
      AND status != 'cancelled'
  `, { replacements: [branchId, from, to] });

  // Tickets resolved
  const [[tickets]] = await sequelize.query(`
    SELECT COUNT(*) as count
    FROM service_tickets
    WHERE branch_id = ? AND DATE(closed_at) BETWEEN ? AND ?
      AND status IN ('resolved', 'closed')
  `, { replacements: [branchId, from, to] });

  // Leads converted
  const [[leads]] = await sequelize.query(`
    SELECT COUNT(*) as count FROM leads
    WHERE branch_id = ? AND status = 'converted'
      AND DATE(updated_at) BETWEEN ? AND ?
  `, { replacements: [branchId, from, to] });

  // Average feedback rating
  const [[feedback]] = await sequelize.query(`
    SELECT COALESCE(AVG(rating), 0) as avg_rating
    FROM feedback
    WHERE branch_id = ? AND DATE(created_at) BETWEEN ? AND ?
  `, { replacements: [branchId, from, to] });

  // Top 5 employees
  const [topEmployees] = await sequelize.query(`
    SELECT e.name, e.role,
      COALESCE(SUM(o.final_amount), 0) as revenue,
      COUNT(DISTINCT st.id) as tickets,
      COALESCE(AVG(f.rating), 0) as rating
    FROM employees e
    LEFT JOIN orders o ON o.employee_id = e.id AND DATE(o.order_date) BETWEEN ? AND ?
    LEFT JOIN service_tickets st ON st.assigned_engineer = e.id AND DATE(st.closed_at) BETWEEN ? AND ?
    LEFT JOIN feedback f ON f.employee_id = e.id AND DATE(f.created_at) BETWEEN ? AND ?
    WHERE e.branch_id = ? AND e.status = 'active'
    GROUP BY e.id
    ORDER BY revenue DESC, tickets DESC
    LIMIT 5
  `, { replacements: [from, to, from, to, from, to, branchId] });

  // Poor feedback (rating <= 2)
  const [poorFeedback] = await sequelize.query(`
    SELECT f.rating, f.comments,
           c.name as customer_name, e.name as employee_name
    FROM feedback f
    JOIN customers c ON f.customer_id = c.id
    LEFT JOIN employees e ON f.employee_id = e.id
    WHERE f.branch_id = ? AND f.rating <= 2
      AND DATE(f.created_at) BETWEEN ? AND ?
    LIMIT 10
  `, { replacements: [branchId, from, to] });

  return {
    branch_name: branchName,
    period: periodLabel,
    total_revenue: revenue.total,
    tickets_resolved: tickets.count,
    leads_converted: leads.count,
    avg_rating: parseFloat(feedback.avg_rating).toFixed(1),
    top_employees: topEmployees.map((e) => ({
      ...e,
      revenue: parseFloat(e.revenue),
      rating: parseFloat(e.rating).toFixed(1),
    })),
    poor_feedback: poorFeedback,
  };
}

function buildEmailHtml(data) {
  const { branch_name, period, total_revenue, tickets_resolved,
          leads_converted, avg_rating, top_employees, poor_feedback } = data;

  const fmt = (n) => Number(n).toLocaleString('en-IN');
  const topEmpRows = top_employees.map((e) => `
    <tr>
      <td style="padding:8px 12px">${e.name}</td>
      <td style="padding:8px 12px;text-transform:capitalize">${e.role}</td>
      <td style="padding:8px 12px">₹${fmt(e.revenue)}</td>
      <td style="padding:8px 12px">${e.tickets}</td>
      <td style="padding:8px 12px">${e.rating}/5 ⭐</td>
    </tr>
  `).join('');

  const poorRows = poor_feedback.map((f) => `
    <li style="margin-bottom:6px">
      <strong>${f.customer_name}</strong> — Rating: ${f.rating}/5
      ${f.comments ? `— "${f.comments}"` : ''}
      ${f.employee_name ? `(Employee: ${f.employee_name})` : ''}
    </li>
  `).join('');

  return `
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"></head>
<body style="font-family:Arial,sans-serif;background:#F0F4F8;margin:0;padding:20px">
  <div style="max-width:700px;margin:0 auto;background:#fff;border-radius:12px;overflow:hidden;box-shadow:0 4px 20px rgba(0,0,0,0.1)">

    <!-- Header -->
    <div style="background:linear-gradient(135deg,#1A3C6B,#2E6DA4);padding:28px 32px;color:#fff">
      <h1 style="margin:0;font-size:22px">📊 Weekly Performance Report</h1>
      <p style="margin:8px 0 0;opacity:0.85;font-size:14px">${branch_name} &nbsp;|&nbsp; ${period}</p>
    </div>

    <!-- KPIs -->
    <div style="display:flex;padding:24px 32px;gap:16px;background:#F8FAFC;flex-wrap:wrap">
      ${[
        ['💰 Revenue', `₹${fmt(total_revenue)}`],
        ['🔧 Tickets Resolved', tickets_resolved],
        ['🎯 Leads Converted', leads_converted],
        ['⭐ Avg Rating', `${avg_rating}/5`],
      ].map(([label, val]) => `
        <div style="background:#fff;border-radius:10px;padding:16px 20px;flex:1;min-width:120px;box-shadow:0 2px 8px rgba(0,0,0,0.06);text-align:center">
          <div style="font-size:22px;font-weight:bold;color:#1A3C6B">${val}</div>
          <div style="font-size:12px;color:#6B7E95;margin-top:4px">${label}</div>
        </div>
      `).join('')}
    </div>

    <!-- Top Employees -->
    <div style="padding:24px 32px">
      <h2 style="color:#1A3C6B;font-size:16px;margin:0 0 16px">🏆 Top Employees</h2>
      <table style="width:100%;border-collapse:collapse;font-size:13px">
        <thead>
          <tr style="background:#1A3C6B;color:#fff">
            <th style="padding:10px 12px;text-align:left">Name</th>
            <th style="padding:10px 12px;text-align:left">Role</th>
            <th style="padding:10px 12px;text-align:left">Revenue</th>
            <th style="padding:10px 12px;text-align:left">Tickets</th>
            <th style="padding:10px 12px;text-align:left">Rating</th>
          </tr>
        </thead>
        <tbody>
          ${topEmpRows || '<tr><td colspan="5" style="padding:12px;text-align:center;color:#999">No data</td></tr>'}
        </tbody>
      </table>
    </div>

    ${poor_feedback.length > 0 ? `
    <!-- Poor Feedback -->
    <div style="padding:0 32px 24px">
      <div style="background:#FEF0E7;border-left:4px solid #E74C3C;border-radius:8px;padding:16px 20px">
        <h3 style="color:#E74C3C;margin:0 0 12px;font-size:15px">⚠️ Poor Feedback Alerts (Rating ≤ 2)</h3>
        <ul style="margin:0;padding-left:16px;color:#555;font-size:13px">
          ${poorRows}
        </ul>
      </div>
    </div>
    ` : ''}

    <!-- Footer -->
    <div style="background:#1A3C6B;padding:16px 32px;text-align:center">
      <p style="color:#ffffff99;font-size:12px;margin:0">
        Auto-generated by Sales & Service Management System &nbsp;|&nbsp;
        ${new Date().toLocaleDateString('en-IN')}
      </p>
    </div>
  </div>
</body>
</html>`;
}

function getPeriodRange() {
  const now = new Date();
  const lastMonday = new Date(now);
  lastMonday.setDate(now.getDate() - 7);

  const fmt = (d) => d.toISOString().split('T')[0];
  const label = `${fmt(lastMonday)} to ${fmt(new Date(now.getTime() - 86400000))}`;

  return {
    from: fmt(lastMonday),
    to: fmt(new Date(now.getTime() - 86400000)),
    periodLabel: label,
  };
}

module.exports = { buildBranchReport };
