const swaggerDocument = {
  openapi: '3.0.3',
  info: {
    title: 'EatWisely Backend API',
    version: '2.0.0',
    description:
      'Backend API for the EatWisely Bro Ayurvedic food wisdom app.\n\n' +
      '**Authentication:** Most endpoints require a Firebase ID token. ' +
      'Click the **Authorize** button above and paste your Firebase ID token ' +
      '(without the "Bearer " prefix — Swagger adds it automatically).'
  },
  servers: [
    {
      url:
        process.env.SWAGGER_SERVER_URL ||
        process.env.RENDER_EXTERNAL_URL ||
        'https://eatwiselybro-backend.onrender.com',
      description: 'Primary API server (set via SWAGGER_SERVER_URL or Render env var)'
    },
    {
      url: 'http://localhost:3000',
      description: 'Local development server'
    }
  ],
  components: {
    securitySchemes: {
      BearerAuth: {
        type: 'http',
        scheme: 'bearer',
        bearerFormat: 'JWT',
        description: 'Firebase ID token. Obtain via Firebase Auth SDK: `await user.getIdToken()`'
      }
    },
    schemas: {
      Error: {
        type: 'object',
        properties: {
          status: { type: 'string', example: 'error' },
          message: { type: 'string' }
        }
      }
    }
  },
  paths: {
    '/': {
      get: {
        tags: ['General'],
        summary: 'Root endpoint',
        description: 'Basic status message and documentation link.',
        responses: {
          '200': {
            description: 'Service is running',
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  properties: {
                    status: { type: 'string', example: 'success' },
                    message: { type: 'string' },
                    docs: { type: 'string', example: '/api-docs' }
                  }
                }
              }
            }
          }
        }
      }
    },
    '/health': {
      get: {
        tags: ['General'],
        summary: 'Health check endpoint',
        description: 'Returns service status, version, and configured API providers.',
        responses: {
          '200': {
            description: 'Service is healthy',
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  properties: {
                    status: { type: 'string', example: 'healthy' },
                    message: { type: 'string' },
                    timestamp: { type: 'string', format: 'date-time' },
                    version: { type: 'string', example: '2.0.0' },
                    project: { type: 'string' },
                    apis: { type: 'object' },
                    features: { type: 'object' }
                  }
                }
              }
            }
          }
        }
      }
    },
    '/food_fact': {
      get: {
        tags: ['AI / Nutrition'],
        summary: 'Generate a short food fact',
        description: 'Returns a short food/Ayurveda fact using an LLM with safe fallback.',
        security: [{ BearerAuth: [] }],
        responses: {
          '200': {
            description: 'Food fact returned',
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  properties: {
                    status: { type: 'string', example: 'success' },
                    fact: { type: 'string' },
                    source: { type: 'string', enum: ['ai', 'fallback'] },
                    timestamp: { type: 'string', format: 'date-time' }
                  }
                }
              }
            }
          },
          '401': {
            description: 'Unauthorized — missing or invalid Firebase ID token',
            content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } }
          },
          '429': {
            description: 'Rate limit exceeded',
            content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } }
          }
        }
      }
    },
    '/compare': {
      post: {
        tags: ['AI / Nutrition'],
        summary: 'Compare two foods for Ayurvedic compatibility',
        description: 'Performs a Viruddha Ahara food compatibility check using classical Ayurvedic rules and AI analysis.',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  food1: { type: 'string', example: 'Milk' },
                  food2: { type: 'string', example: 'Fish' },
                  user_dosha: { type: 'string', description: 'Optional: vata, pitta, or kapha', example: 'vata' },
                  context: { type: 'string', description: 'Optional context such as "night"', example: '' }
                },
                required: ['food1', 'food2']
              }
            }
          }
        },
        responses: {
          '200': {
            description: 'Compatibility analysis result',
            content: { 'application/json': { schema: { type: 'object' } } }
          },
          '400': {
            description: 'Missing food1 or food2',
            content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } }
          },
          '401': {
            description: 'Unauthorized',
            content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } }
          },
          '429': {
            description: 'Rate limit exceeded',
            content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } }
          }
        }
      }
    },
    '/get_all_users': {
      get: {
        tags: ['User Data'],
        summary: 'Get all registered users',
        description: 'Returns a paginated list of all Firebase Auth users with their details.',
        security: [{ BearerAuth: [] }],
        parameters: [
          {
            in: 'query', name: 'maxResults',
            schema: { type: 'integer', default: 100, maximum: 500 },
            description: 'Max users to return (1-500)'
          },
          {
            in: 'query', name: 'nextPageToken',
            schema: { type: 'string' },
            description: 'Pagination token from a previous response'
          }
        ],
        responses: {
          '200': {
            description: 'List of users',
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  properties: {
                    status: { type: 'string', example: 'success' },
                    total: { type: 'integer' },
                    users: {
                      type: 'array',
                      items: {
                        type: 'object',
                        properties: {
                          uid: { type: 'string' },
                          email: { type: 'string' },
                          displayName: { type: 'string' },
                          photoUrl: { type: 'string' },
                          emailVerified: { type: 'boolean' },
                          disabled: { type: 'boolean' },
                          createdAt: { type: 'string', format: 'date-time' },
                          lastLoginAt: { type: 'string', format: 'date-time' }
                        }
                      }
                    },
                    nextPageToken: { type: 'string', nullable: true }
                  }
                }
              }
            }
          },
          '401': {
            description: 'Unauthorized',
            content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } }
          },
          '429': {
            description: 'Rate limit exceeded',
            content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } }
          }
        }
      }
    },
    '/auth/signup': {
      post: {
        tags: ['Auth'],
        summary: 'Create a new user account',
        description: 'Registers a new Firebase user with email and password.',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  email: { type: 'string', format: 'email' },
                  password: { type: 'string', minLength: 6 },
                  displayName: { type: 'string' }
                },
                required: ['email', 'password']
              }
            }
          }
        },
        responses: {
          '201': { description: 'Account created', content: { 'application/json': { schema: { type: 'object' } } } },
          '400': { description: 'Invalid input', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } }
        }
      }
    },
    '/auth/login': {
      post: {
        tags: ['Auth'],
        summary: 'Login with email and password',
        description: 'Authenticates a user and returns an ID token.',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  email: { type: 'string', format: 'email' },
                  password: { type: 'string' }
                },
                required: ['email', 'password']
              }
            }
          }
        },
        responses: {
          '200': { description: 'Login successful', content: { 'application/json': { schema: { type: 'object' } } } },
          '401': { description: 'Invalid credentials', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } }
        }
      }
    },
    '/auth/logout': {
      post: {
        tags: ['Auth'],
        summary: 'Logout',
        description: 'Stateless logout acknowledgement. Requires valid token.',
        security: [{ BearerAuth: [] }],
        responses: {
          '200': { description: 'Logged out', content: { 'application/json': { schema: { type: 'object' } } } },
          '401': { description: 'Unauthorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } }
        }
      }
    },
    '/auth/profile': {
      get: {
        tags: ['Auth'],
        summary: 'Get current user profile',
        description: 'Returns profile info decoded from the Firebase token.',
        security: [{ BearerAuth: [] }],
        responses: {
          '200': { description: 'Profile data', content: { 'application/json': { schema: { type: 'object' } } } },
          '401': { description: 'Unauthorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } }
        }
      },
      put: {
        tags: ['Auth'],
        summary: 'Update user profile',
        description: 'Updates the user display name via Firebase.',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: { displayName: { type: 'string' } },
                required: ['displayName']
              }
            }
          }
        },
        responses: {
          '200': { description: 'Profile updated', content: { 'application/json': { schema: { type: 'object' } } } },
          '401': { description: 'Unauthorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } }
        }
      }
    },
    '/auth/account': {
      delete: {
        tags: ['Auth'],
        summary: 'Delete user account',
        description: 'Permanently deletes the authenticated user account.',
        security: [{ BearerAuth: [] }],
        responses: {
          '200': { description: 'Account deleted', content: { 'application/json': { schema: { type: 'object' } } } },
          '401': { description: 'Unauthorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } }
        }
      }
    }
  }
};

export default swaggerDocument;
