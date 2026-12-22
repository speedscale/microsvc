import { expect, Page, test } from '@playwright/test';

const complianceDown = process.env.COMPLIANCE === 'down';

async function availableBalance(page: Page) {
  const text = await page.getByText('Available Balance').locator('..').locator('p').nth(1).innerText();
  return Number(text.replace(/[^0-9.]/g, ''));
}

test(complianceDown ? 'holds the transfer when compliance is down' : 'moves $125 to savings', async ({ page }) => {
  await test.step('Sign in', async () => {
    await page.goto('/login');
    await page.getByPlaceholder('Enter your username or email').fill('harper.clark.001');
    await page.getByPlaceholder('Enter your password').fill('SimUser123!');
    await page.getByRole('button', { name: 'Sign in' }).click();
    await expect(page).toHaveURL(/dashboard/);
  });

  await page.getByRole('button', { name: 'Start Transfer Review' }).click();
  const submit = page.getByRole('button', { name: 'Process Transfer' });
  await expect(page.getByLabel(/^Amount/)).toHaveValue('125.00');
  const before = await availableBalance(page);

  await test.step('Submit the transfer', async () => {
    const started = Date.now();
    await submit.click();
    await expect(page.getByText('Transfer Successful!').or(page.locator('form .text-red-800'))).toBeVisible({ timeout: 20_000 });
    console.log(`Page answered after ${((Date.now() - started) / 1000).toFixed(1)}s`);
  });

  if (complianceDown) {
    console.log(`Page says: ${await page.locator('form .text-red-800').innerText()}`);
  } else {
    await expect(page.getByText('Transfer Successful!')).toBeVisible();
  }
  await page.screenshot({ path: 'results/after-submit.png' });

  await test.step('Check the balance', async () => {
    await page.reload();
    await expect(submit).toBeVisible();
    const after = await availableBalance(page);
    console.log(`Checking balance: ${before} before, ${after} after`);
    expect(before - after).toBeCloseTo(complianceDown ? 0 : 125, 2);
  });
});
