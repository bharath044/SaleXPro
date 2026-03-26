const cron = require('node-cron');
const { sequelize } = require('../config/database');
const { sendEmail } = require('../utils/email.util');
const { sendPushNotification } = require('../utils/notification.util');

// Runs every day at 9:00 AM
cron.schedule('0 9 * * *', async () => {
  console.log('⏰ Running warranty expiry check...');
  try {
    const [expiringSoon] = await sequelize.query(`
      SELECT
        o.id, o.warranty_end_date,
        c.name as customer_name, c.email as customer_email, c.phone,
        p.name as product_name,
        e.name as sales_person_name, e.email as sales_email,
        b.name as branch_name
      FROM orders o
      JOIN customers c ON o.customer_id = c.id
      JOIN products p ON o.product_id = p.id
      JOIN employees e ON o.employee_id = e.id
      JOIN branches b ON o.branch_id = b.id
      WHERE o.warranty_end_date <= DATE_ADD(CURDATE(), INTERVAL 30 DAY)
        AND o.warranty_end_date >= CURDATE()
        AND o.warranty_alert_sent = 0
    `);

    for (const order of expiringSoon) {
      // Email to customer
      await sendEmail({
        to: order.customer_email,
        subject: `Warranty Expiring Soon - ${order.product_name}`,
        html: `
          <p>Dear ${order.customer_name},</p>
          <p>Your warranty for <strong>${order.product_name}</strong> expires on
          <strong>${order.warranty_end_date}</strong>.</p>
          <p>Please contact us to extend your AMC/warranty.</p>
          <p>Branch: ${order.branch_name}</p>
        `,
      });

      // Notify sales person
      await sendEmail({
        to: order.sales_email,
        subject: `Warranty Alert: ${order.customer_name}`,
        html: `<p>Warranty for ${order.product_name} (${order.customer_name}) expires on ${order.warranty_end_date}.</p>`,
      });

      // Mark alert as sent
      await sequelize.query(
        'UPDATE orders SET warranty_alert_sent = 1 WHERE id = ?',
        { replacements: [order.id] }
      );
    }
    console.log(`✅ Warranty alerts sent for ${expiringSoon.length} orders`);
  } catch (err) {
    console.error('❌ Warranty alert job error:', err);
  }
});
