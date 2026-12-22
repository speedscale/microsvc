import { render, screen } from '@testing-library/react';
import DepositPage from '../[id]/deposit/page';
import TransferPage from '../[id]/transfer/page';
import WithdrawPage from '../[id]/withdraw/page';
import { AccountsAPI } from '@/lib/api/accounts';

jest.mock('next/navigation', () => ({
  useParams: () => ({ id: '1' }),
  useRouter: () => ({ push: jest.fn() }),
  useSearchParams: () => new URLSearchParams(),
}));
jest.mock('@/components/auth/ProtectedRoute', () => ({ children }: { children: React.ReactNode }) => children);
jest.mock('@/components/layout/AuthenticatedLayout', () => ({ children }: { children: React.ReactNode }) => children);
jest.mock('@/lib/api/accounts');

// The accounts service returns no currency field.
const account = { id: 1, accountNumber: '1001', accountType: 'CHECKING', balance: 5000 };

test.each([
  ['Make a Deposit', DepositPage],
  ['Transfer Money', TransferPage],
  ['Withdraw', WithdrawPage],
])('%s renders the balance in USD when the account has no currency', async (heading, Page) => {
  (AccountsAPI.getAccount as jest.Mock).mockResolvedValue({ success: true, data: account });
  (AccountsAPI.getAccounts as jest.Mock).mockResolvedValue({ success: true, data: [account, { ...account, id: 2 }] });
  render(<Page />);
  expect(await screen.findByRole('heading', { level: 1, name: new RegExp(heading) })).toBeInTheDocument();
  expect(screen.getAllByText(/\$5,000\.00/).length).toBeGreaterThan(0);
});
