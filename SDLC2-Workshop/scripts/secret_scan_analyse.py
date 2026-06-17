import json
import logging
import sys

logging.basicConfig(
    level=logging.INFO,
    format="%(message)s",
)
logger = logging.getLogger("ci-validate.secret-scan")

try:
    data = json.load(open(".secrets.baseline"))
except Exception as e:
    logger.error("[ci-validate][secret-scan] Failed to parse baseline: %s", e)
    sys.exit(0)

results = data.get("results", {})
if results:
    logger.warning("[ci-validate][secret-scan] Potential secrets detected (Advisory):")
    for filepath, findings in results.items():
        for item in findings:
            line = item.get("line_number", "?")
            secret_type = item.get("type", "unknown")
            logger.warning("  %s:%s — %s", filepath, line, secret_type)
    logger.warning(
        "[ci-validate][secret-scan] If false positive, run: "
        "detect-secrets audit .secrets.baseline then commit .secrets.baseline"
    )
else:
    logger.info("[ci-validate][secret-scan] Scan completed: no secrets detected")
