
const app = require('./app');
const provisionInitialAdministrator = require('./database/seed');

const PORT = process.env.PORT || 5000;

const server = app.listen(PORT, () => {
  console.log(`Medaris API running on port ${PORT}`);

  provisionInitialAdministrator().catch((error) => {
    console.error('Initial administrator provisioning failed:', error.message);
  });
});

module.exports = server;
