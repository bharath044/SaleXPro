const cron = require('node-cron');
const { sequelize } = require('../config/database');
const { sendPushNotification } = require('../utils/notification.util');

// Runs every day at 9:00 AM
cron.schedule('0 9 * * *', async () => {
  console.log('⏰ Running follow-up reminder check...');
  try {
    const [followups] = await sequelize.query(`
      SELECT
        sv.id, sv.next_followup, sv.customer_id,
        c.name as customer_name,
        e.id as employee_id, e.name as employee_name
      FROM sales_visits sv
      JOIN customers c ON sv.customer_id = c.id
      JOIN employees e ON sv.employee_id = e.id
      WHERE DATE(sv.next_followup) = CURDATE()
        AND sv.status NOT IN ('closed', 'converted')
    `);

    for (const followup of followups) {
      await sendPushNotification({
        employeeId: followup.employee_id,
        title: 'Follow-up Reminder',
        body: `You have a follow-up with ${followup.customer_name} today`,
        data: { type: 'followup', visit_id: String(followup.id) },
      });
    }
    console.log(`✅ Follow-up reminders saved: ${followups.length}`);
  } catch (err) {
    console.error('❌ Follow-up reminder job error:', err);
  }
});
