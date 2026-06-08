import http from "k6/http";
import { check } from "k6";

export const options = {
  vus: 20,
  duration: "2m",
  thresholds: {
    http_req_failed: ["rate<0.01"],
    http_req_duration: ["p(95)<300", "p(99)<750"],
  },
};

export default function () {
  const base = __ENV.PERF_API_BASE_URL;
  const token = __ENV.PERF_ACCESS_TOKEN;
  const caseId = __ENV.PERF_CASE_ID;
  const response = http.get(`${base}/api/v1/cases/${caseId}`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  check(response, { "status is 200": (r) => r.status === 200 });
}
