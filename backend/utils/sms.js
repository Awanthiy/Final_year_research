// ==========================================================
// TEXT.LK SMS HELPER (shared)
// ==========================================================

async function sendTextLkSms({ phoneNumber, message }) {
  try {
    const apiToken = process.env.TEXTLK_API_TOKEN;
    const senderId = process.env.TEXTLK_SENDER_ID || 'TextLKDemo';

    if (!apiToken) {
      console.error('TEXTLK_API_TOKEN is missing in .env');
      return { success: false, message: 'SMS service is not configured.' };
    }

    if (!phoneNumber) {
      return { success: false, message: 'Phone number is missing.' };
    }

    // 0786674274 -> 94786674274
    let recipient = String(phoneNumber).trim().replace(/[\s-]/g, '');

    if (recipient.startsWith('+')) {
      recipient = recipient.substring(1);
    }

    if (recipient.startsWith('0')) {
      recipient = '94' + recipient.substring(1);
    }

    if (!recipient.startsWith('94')) {
      recipient = '94' + recipient;
    }

    const response = await fetch('https://app.text.lk/api/v3/sms/send', {
      method: 'POST',

      headers: {
        Authorization: `Bearer ${apiToken}`,
        'Content-Type': 'application/json',
        Accept: 'application/json',
      },

      body: JSON.stringify({
        recipient,
        sender_id: senderId,
        type: 'plain',
        message,
      }),
    });

    const data = await response.json();

    if (!response.ok) {
      console.error('Text.lk SMS API error:', response.status, data);

      return {
        success: false,
        message: data?.message || 'Failed to send SMS.',
      };
    }

    console.log(`SMS sent successfully to ${recipient}`);

    return { success: true, data };
  } catch (err) {
    console.error('Text.lk SMS error:', err);
    return { success: false, message: 'Failed to send SMS.' };
  }
}

module.exports = { sendTextLkSms };