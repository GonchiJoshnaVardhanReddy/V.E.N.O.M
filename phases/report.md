# Phase 5: Reporting

## Objectives
- Generate comprehensive report
- Export in multiple formats
- Save findings
- Clean up session

## Report Generation

### Generate All Formats
```bash
/report generate all
```

### Generate Specific Format
```bash
/report generate markdown
/report generate html
/report generate json
```

### Preview Report
```bash
/report preview
```

## Report Contents

### Executive Summary
- High-level overview
- Risk assessment
- Business impact
- Key recommendations

### Scope
- In-scope targets
- Out-of-scope items
- Testing period

### Findings
For each finding:
- ID and title
- Severity rating
- Description
- Steps to reproduce
- Impact
- POC
- Remediation

### Statistics
- Total findings by severity
- Findings by type
- Findings by location

### Recommendations
- Immediate actions (Critical/High)
- Short-term (Medium)
- Long-term (Low/Informational)

## Save Report

### Save Location Options
```bash
/report save ask              # Ask each time
/report save local ~/reports  # Local folder
/report save git              # Git repository
/report save both             # Both options
```

### Recommended Structure
```
reports/
├── 2026-04-14-example.com.md
├── 2026-04-14-example.com.html
├── 2026-04-14-example.com.json
└── index.json                # All reports index
```

## Session Cleanup

### Save Session State
```bash
/bugbounty save
```

### Clear Context (if needed)
```bash
/context clear
/context reset
```

### End Engagement
```bash
/bugbounty end
```

## Output Files

```
reports/
├── report.md
├── report.html
├── report.json
└── report-[date].md

engagement/
├── scope.txt
├── findings/
├── screenshots/
├── pocs/
└── raw-data/
```

## Post-Engagement

### Documentation
- Update findings index
- Archive raw data
- Tag successful techniques

### Follow-up
- Track submission status
- Respond to duplicates
- Update methodology based on findings

## End of Engagement
```
/bugbounty end
```

Report saved. Thank you for hunting!
