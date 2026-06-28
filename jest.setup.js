// Jest setup file
// Add global test utilities and mocks here

// Mock console methods for cleaner test output
global.console = {
  ...console,
  log: jest.fn(),
  debug: jest.fn(),
  info: jest.fn(),
};

// Mock process.env
process.env = {
  ...process.env,
  NODE_ENV: 'test',
};