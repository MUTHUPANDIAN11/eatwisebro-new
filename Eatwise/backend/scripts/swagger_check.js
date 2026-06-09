import swaggerJsdoc from 'swagger-jsdoc';

const options = {
  definition: {
    openapi: '3.0.3',
    info: { title: 'EatWisely Backend API', version: '1.0.0' },
    servers: [{ url: 'http://localhost:3000' }]
  },
  apis: ['./src/routes.js']
};

try {
  const spec = swaggerJsdoc(options);
  console.log('ok', Object.keys(spec));
} catch (e) {
  console.error('ERROR:', e);
  process.exit(1);
}
