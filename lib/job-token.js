import crypto from "crypto";

/*
 * The private "manage" key for a jobs-board post.
 *
 * Whoever posts a job gets this once, in their browser and in the link on the
 * success screen. Accepting a bid needs it, so nobody else can pick a winner
 * on somebody else's job. It is derived from the job id and a server secret,
 * so there is nothing extra to store and nothing to leak from the database.
 */
const SECRET = () => process.env.JOB_TOKEN_SECRET || process.env.SUPABASE_SERVICE_KEY || "";

export function jobToken(jobId) {
  return crypto.createHmac("sha256", SECRET()).update(`job:${jobId}`).digest("base64url").slice(0, 24);
}

export function jobTokenOk(jobId, token) {
  if (!SECRET() || !jobId || typeof token !== "string") return false;
  const a = Buffer.from(jobToken(jobId));
  const b = Buffer.from(token);
  return a.length === b.length && crypto.timingSafeEqual(a, b);
}
