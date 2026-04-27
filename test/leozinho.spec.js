const { test, expect } = require('@playwright/test');

test('Verify Leozinho Plantas Login Page', async ({ page }) => {
  // We assume the flutter app is running on localhost:5000
  await page.goto('http://localhost:5000');

  // Flutter web sometimes takes a bit to load
  await page.waitForTimeout(5000);

  // Check if the title or some text is present
  // Note: Flutter Web rendering can make traditional selectors difficult, 
  // but it usually exposes labels and text for accessibility.
  const bodyText = await page.innerText('body');
  
  // Checking if the login page content exists
  expect(bodyText).toContain('Entrar - Plant Store');
  expect(bodyText).toContain('loja de plantas');
});
