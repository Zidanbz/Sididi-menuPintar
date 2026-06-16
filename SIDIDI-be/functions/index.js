const dotenv = require('dotenv');

dotenv.config();
if (!process.env.K_SERVICE) {
  dotenv.config({ path: '.env.local', override: true });
}

const { onRequest } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');

const app = require('./app');

const port = process.env.SIDIDI_PORT || process.env.PORT || 4000;
const functionRegion =
  process.env.SIDIDI_FUNCTION_REGION || process.env.FUNCTION_REGION || 'asia-southeast2';
const geminiApiKey = defineSecret('GEMINI_API_KEY');

const sididiApi = onRequest(
  {
    region: functionRegion,
    maxInstances: 10,
    secrets: [geminiApiKey],
  },
  app,
);

exports.sididiApi = sididiApi;

if (require.main === module) {
  app.listen(port, () => {
    console.log(`SIDIDI API running on port ${port}`);
  });
}
