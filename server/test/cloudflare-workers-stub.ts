// Stands in for the `cloudflare:workers` module under Node, so the Budget
// class can be tested against a real SQLite (node:sqlite) database.
export class DurableObject {
  constructor(
    public ctx: unknown,
    public env: unknown,
  ) {}
}
