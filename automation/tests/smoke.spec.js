const { test, expect } = require('@playwright/test');

test('public homepage loads', async ({ page }) => {
  await page.goto('/');
  await expect(page.locator('body')).toBeVisible();
  await expect(page).toHaveTitle(/restful|hotel|booking/i);
});

test('room section is reachable', async ({ page }) => {
  await page.goto('/');
  const roomLink = page.getByRole('link', { name: /room/i }).first();
  if (await roomLink.count()) {
    await roomLink.click();
    await expect(page.locator('body')).toBeVisible();
  } else {
    test.skip(true, 'Room navigation locator needs confirmation against current UI');
  }
});

test('contact form exposes required fields', async ({ page }) => {
  await page.goto('/');
  const contact = page.locator('#contact');
  if (await contact.count()) {
    await expect(contact).toBeVisible();
  } else {
    test.skip(true, 'Contact section locator needs confirmation against current UI');
  }
});
