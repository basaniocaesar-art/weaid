// A marketplace job as anyone on the internet may see it: the work, never the
// person who posted it. Their name, phone and email only reach the pro whose
// bid they accept.
const PRIVATE = /^(customer_|poster_)|(^|_)(phone|email|contact|address)$|^user_id$/;

export function publicJob(job) {
  if (!job) return job;
  return Object.fromEntries(Object.entries(job).filter(([k]) => !PRIVATE.test(k)));
}
