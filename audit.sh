#!/usr/bin/env bash
# GitHub Repository Health & Audit CLI Tool

USER_LOGIN=$(gh api /user --jq '.login')
REPORT_FILE="AUDIT_REPORT.md"

echo "# GitHub Repository Audit Report (@$USER_LOGIN)" > "$REPORT_FILE"
echo "Generated on: $(date -u '+%Y-%m-%d %H:%M UTC')" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "| Repository | Visibility | License | Default Branch | Open Issues | Status |" >> "$REPORT_FILE"
echo "|---|---|---|---|---|---|" >> "$REPORT_FILE"

gh api "/users/$USER_LOGIN/repos?per_page=100&sort=updated" --jq '.[] | "\(.name)|\(.private)|\(.license.spdx_id // "MISSING")|\(.default_branch)|\(.open_issues_count)"' | while IFS='|' read -r name is_private license branch issues; do
    vis="Public"
    [ "$is_private" = "true" ] && vis="Private"
    
    status="Good"
    [ "$license" = "MISSING" ] && status="Missing License"
    
    echo "| **$name** | $vis | \`$license\` | \`$branch\` | $issues | $status |" >> "$REPORT_FILE"
done

echo "Audit complete! Report saved to $REPORT_FILE"
