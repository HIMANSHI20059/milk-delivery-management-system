// Test script for Milk Delivery Management System
// Run with: node test-milk-system.js

const http = require('http');

// Configuration
const N8N_HOST = 'localhost';
const N8N_PORT = 5678;

// Test data
const testTransaction = {
  customer_name: 'Test Customer',
  customer_phone: '+919876543219',
  quantity_liters: 1.5,
  price_per_liter: 45.00,
  payment_method: 'cash',
  delivery_address: 'Test Address, Bangalore',
  customer_email: 'test@example.com'
};

console.log('🧪 Testing Milk Delivery Management System');
console.log('==========================================\n');

function makeRequest(path, data, method = 'POST') {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: N8N_HOST,
      port: N8N_PORT,
      path: `/webhook/${path}`,
      method: method,
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(JSON.stringify(data))
      }
    };

    const req = http.request(options, (res) => {
      let body = '';
      res.on('data', (chunk) => {
        body += chunk;
      });
      res.on('end', () => {
        try {
          const response = JSON.parse(body);
          resolve({ statusCode: res.statusCode, data: response });
        } catch (e) {
          resolve({ statusCode: res.statusCode, data: body });
        }
      });
    });

    req.on('error', (err) => {
      reject(err);
    });

    if (data) {
      req.write(JSON.stringify(data));
    }
    req.end();
  });
}

async function testFormEndpoint() {
  console.log('1️⃣ Testing Transaction Form Access...');
  try {
    const response = await makeRequest('milk-transaction-form', null, 'GET');
    if (response.statusCode === 200 && response.data.includes('Milk Delivery Transaction')) {
      console.log('   ✅ Transaction form loads successfully\n');
      return true;
    } else {
      console.log('   ❌ Transaction form failed to load\n');
      return false;
    }
  } catch (error) {
    console.log('   ❌ Error accessing form:', error.message, '\n');
    return false;
  }
}

async function testTransactionAPI() {
  console.log('2️⃣ Testing Transaction API...');
  try {
    const response = await makeRequest('milk-transaction-api', testTransaction);

    if (response.statusCode === 200 && response.data.success) {
      console.log('   ✅ Transaction created successfully');
      console.log('   📋 Transaction ID:', response.data.transaction_id);
      console.log('   💰 Amount: ₹' + response.data.amount);
      console.log('   👤 Customer:', response.data.customer_name, '\n');
      return true;
    } else {
      console.log('   ❌ Transaction creation failed');
      console.log('   Error:', response.data.error || 'Unknown error', '\n');
      return false;
    }
  } catch (error) {
    console.log('   ❌ API Error:', error.message, '\n');
    return false;
  }
}

async function testInvalidTransaction() {
  console.log('3️⃣ Testing Input Validation...');
  const invalidData = {
    customer_name: '',
    customer_phone: 'invalid',
    quantity_liters: -1,
    price_per_liter: 0,
    payment_method: 'invalid'
  };

  try {
    const response = await makeRequest('milk-transaction-api', invalidData);

    if (response.statusCode === 200 && !response.data.success) {
      console.log('   ✅ Input validation working (correctly rejected invalid data)\n');
      return true;
    } else {
      console.log('   ❌ Input validation failed\n');
      return false;
    }
  } catch (error) {
    console.log('   ❌ Validation test error:', error.message, '\n');
    return false;
  }
}

async function testInventoryCheck() {
  console.log('4️⃣ Testing Inventory Management...');
  const largeOrder = {
    customer_name: 'Large Order Test',
    customer_phone: '+919876543218',
    quantity_liters: 1000, // Very large quantity
    price_per_liter: 45.00,
    payment_method: 'cash',
    delivery_address: 'Test Address'
  };

  try {
    const response = await makeRequest('milk-transaction-api', largeOrder);

    if (response.statusCode === 200 && !response.data.success &&
        response.data.error && response.data.error.includes('inventory')) {
      console.log('   ✅ Inventory validation working (sufficient stock check)\n');
      return true;
    } else {
      console.log('   ❌ Inventory check may not be working properly\n');
      return false;
    }
  } catch (error) {
    console.log('   ❌ Inventory test error:', error.message, '\n');
    return false;
  }
}

function displaySummary(results) {
  console.log('📊 Test Summary');
  console.log('===============');

  const tests = [
    { name: 'Form Access', result: results.formTest },
    { name: 'API Transaction Creation', result: results.apiTest },
    { name: 'Input Validation', result: results.validationTest },
    { name: 'Inventory Management', result: results.inventoryTest }
  ];

  tests.forEach(test => {
    const icon = test.result ? '✅' : '❌';
    console.log(`${icon} ${test.name}`);
  });

  const passed = tests.filter(t => t.result).length;
  const total = tests.length;

  console.log(`\n🎯 Overall: ${passed}/${total} tests passed`);

  if (passed === total) {
    console.log('🎉 All tests passed! Your milk delivery system is ready.');
  } else {
    console.log('⚠️  Some tests failed. Please check the system configuration.');
    console.log('   - Ensure PostgreSQL is running and credentials are correct');
    console.log('   - Verify n8n workflows are imported and active');
    console.log('   - Check SMTP settings for email notifications');
  }
}

async function runTests() {
  const results = {};

  // Wait a moment for n8n to be ready
  console.log('⏳ Waiting for n8n to be ready...');
  await new Promise(resolve => setTimeout(resolve, 3000));

  results.formTest = await testFormEndpoint();
  results.apiTest = await testTransactionAPI();
  results.validationTest = await testInvalidTransaction();
  results.inventoryTest = await testInventoryCheck();

  displaySummary(results);

  console.log('\n📚 Next Steps:');
  console.log('- Access the web form at: http://localhost:5678/webhook/milk-transaction-form');
  console.log('- Monitor automated workflows in n8n dashboard');
  console.log('- Set up daily schedule triggers for reminders');
  console.log('- Configure mobile app integration');
  console.log('- Add supplier management workflows\n');

  console.log('🏗️  Your Milk Delivery Management System is now deployed!');
}

runTests().catch(error => {
  console.error('💥 Test suite failed:', error);
  process.exit(1);
});
