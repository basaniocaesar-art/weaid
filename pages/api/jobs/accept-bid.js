import { getJobById, updateJob, updateBid, rejectOtherBids, getBidsByJob } from "../../../lib/supabase.js";
import { jobTokenOk } from "../../../lib/job-token.js";

/*
 * Only the person who posted the job can pick the winning bid: the request
 * must carry the job's manage token (lib/job-token.js), which they got when
 * they posted it. The bid must belong to this job. The winner's phone number
 * goes back to the poster, since that is the point of accepting.
 */
export default async function handler(req, res) {
  if (req.method !== "POST") {
    return res.status(405).json({ error: "Method not allowed" });
  }

  try {
    const { jobId, bidId, token } = req.body || {};

    if (!jobId || !bidId) {
      return res.status(400).json({ error: "Missing jobId or bidId" });
    }
    if (!jobTokenOk(jobId, token)) {
      return res.status(403).json({ error: "Only the person who posted this job can accept a bid. Open the job from the link you got when you posted it." });
    }

    const job = await getJobById(jobId);
    if (!job) return res.status(404).json({ error: "Job not found" });
    if (job.status !== "open") return res.status(400).json({ error: "Job is no longer open" });

    const bid = (await getBidsByJob(jobId)).find((b) => b.id === bidId);
    if (!bid) return res.status(404).json({ error: "That bid is not on this job" });

    const acceptedBid = await updateBid(bidId, { status: "accepted" });
    await rejectOtherBids(jobId, bidId);
    await updateJob(jobId, { status: "in_progress", accepted_bid_id: bidId });

    return res.status(200).json({
      jobId,
      acceptedBid: {
        id: acceptedBid.id,
        providerName: acceptedBid.provider_name,
        providerPhone: acceptedBid.provider_phone,
        amount: acceptedBid.amount,
      },
      status: "in_progress",
    });
  } catch (err) {
    console.error("[jobs/accept-bid]", err);
    return res.status(500).json({ error: "Could not accept the bid. Please try again." });
  }
}
