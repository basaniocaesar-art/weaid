import { getJobs } from "../../../lib/supabase.js";
import { publicJob } from "../../../lib/public-job.js";

export default async function handler(req, res) {
  if (req.method !== "GET") {
    return res.status(405).json({ error: "Method not allowed" });
  }

  try {
    const { category, city, page = 1 } = req.query;
    const status = "open"; // the public board never lists other people's finished/cancelled jobs
    const limit = Math.min(parseInt(req.query.limit) || 20, 50);

    const result = await getJobs({
      category: category || null,
      city: city || null,
      status,
      page: parseInt(page),
      limit: parseInt(limit),
    });

    // Public endpoint: the board shows the job, never who posted it. Contact
    // details only go to the pro whose bid is accepted (jobs/[id] + bids).
    const jobs = (result.jobs || []).map(publicJob);

    return res.status(200).json({
      jobs,
      total: result.total,
      page: parseInt(page),
      limit: parseInt(limit),
    });
  } catch (err) {
    console.error("[jobs/list]", err);
    return res.status(500).json({ error: err.message });
  }
}
