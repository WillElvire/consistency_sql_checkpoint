# Concurrency & Distributed Database Checkpoint

## Part 1 – Transaction Management (Conceptual)

### 1. Concurrency issue

Two simultaneous transfers touching the same account (e.g. same source account) can cause **lost updates** or **inconsistent balances** if both read the same old balance and then each writes a new one without seeing the other’s update.

### 2. Locking mechanism

Use **row-level locks** on the involved account rows:

- **Shared lock (S)** for *reading balances* when no update is planned.
- **Exclusive lock (X)** for *updating balances* (debit/credit during transfer).

For a transfer A→B:
- Acquire X lock on both account rows (source and destination) before changing balances.
- Perform debit/credit.
- Commit, then release locks.

This prevents another transfer from updating the same account at the same time.

### 3. Pessimistic vs optimistic locking

- Use **pessimistic locking** here:
  - Banking transfers are **high-value, low-tolerance for conflict**.
  - We prefer to block briefly rather than detect conflicts later and roll back.
  - Pessimistic X locks on accounts ensure serializable behavior for balances.

Optimistic locking (version numbers, retries) is better when conflicts are rare and reads dominate writes; for balances, we want strict correctness up front.

### 4. Schedule table (simplified)

Assume two transactions T1 and T2 both transfer from account A (initial balance 1000):

| Step | T1 operations                 | T2 operations                 | Comment              | Safe? |
|------|------------------------------|-------------------------------|----------------------|-------|
| 1    | **LOCK-X(A)**                |                               | T1 gets X lock       | Yes   |
| 2    | READ A.balance (=1000)       |                               |                      | Yes   |
| 3    | WRITE A.balance (=900)       |                               |                      | Yes   |
| 4    | COMMIT, **UNLOCK(A)**        |                               |                      | Yes   |
| 5    |                               | **LOCK-X(A)**                | T2 now can lock A    | Yes   |
| 6    |                               | READ A.balance (=900)        | Sees updated value   | Yes   |
| 7    |                               | WRITE A.balance (=800)       |                      | Yes   |
| 8    |                               | COMMIT, **UNLOCK(A)**        |                      | Yes   |

This schedule is **serializable and safe**: T1 then T2.

Unsafe (no locking) example: both read 1000 and both write, ending at 900 instead of 800 → **lost update**.

---

## Part 2 – Distributed Database Planning (High-Level)

### 1. Horizontal fragmentation (Customers by branch)

Table: `Customers(id, name, address, branch, email, phone, ... )`

- **Fragment 1 (Tunis):** `Customers_Tunis = { rows WHERE branch = 'Tunis' }`
- **Fragment 2 (Sousse):** `Customers_Sousse = { rows WHERE branch = 'Sousse' }`
- **Fragment 3 (Sfax):** `Customers_Sfax = { rows WHERE branch = 'Sfax' }`

Each branch primarily stores and manages its **own customers** locally, improving locality and performance.

### 2. Vertical fragmentation

Example: move login-related data into a separate table.

- Main table `Customers(id, name, address, branch, ... )`
- Vertical fragment `CustomerAuth(customer_id, email, hashed_password, last_login, ...)`

This separates **authentication-sensitive data** from general customer profile data, allowing different security or access patterns.

### 3. What to replicate across all branches?

- **Customer core info (id, name, branch, contact):**
  - Often needed at any branch (e.g. if a customer visits another branch).
  - Can be replicated (or at least cached/partially replicated) so identity and basic details are available everywhere.

- **Account balances:**
  - Should be **logically consistent globally** (money is fungible across branches).
  - Either keep in a **centralized service** with strong consistency or replicate with strong consistency protocols.
  - For simplicity, you can consider balances replicated (or centrally stored but accessible) so any branch can show up-to-date balances.

- **Transaction history:**
  - Typically **large** and mostly read-only (after commit).
  - Could be **partially replicated**: each branch stores local transactions, plus a summarized or delayed copy for others.
  - Full replication everywhere can be expensive; better to centralize or shard with read replicas as needed.

### 4. Static vs dynamic allocation for transaction history

- **Static allocation**: Decide ahead of time which branch/server holds which subset of history (e.g. by branch or time range), and keep it fixed.
- **Dynamic allocation**: Move/redistribute history based on load, usage, or storage constraints.

For a small banking system checkpoint:

- I would choose **static allocation** for transaction history:
  - Simpler to reason about and implement.
  - Each branch keeps its own detailed history; a central store or reporting node can aggregate.
  - Avoids the complexity of dynamic rebalancing and routing in an educational context.

In a large, real system with varying traffic, **dynamic allocation** (with automated re-sharding and replication) could help balance storage and query load, but that’s beyond the scope of a basic checkpoint.
