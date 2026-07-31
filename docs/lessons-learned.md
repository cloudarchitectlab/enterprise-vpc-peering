# Lessons Learned

## What Worked Well

- Add successful approaches, tools, or design choices.

## Challenges

- Document technical difficulties, incorrect assumptions, or unexpected behavior.

## Improvements

- Identify changes that would make the next implementation faster, safer, or clearer.

## Future Enhancements

- Record valuable ideas that were intentionally deferred.

## Tooling and Standards Feedback

Document anything that should improve CAL CLI, repository templates, or Cloud Architect Lab engineering standards.

## Lesson: Partial Terraform Applies

Terraform successfully created resources that had already been provisioned before the deployment, encountered an AWS service quota limit.

Recovery required:

- Inspecting Terraform state
- Understanding which resources had already been created
- Cleaning up unused AWS resources
- Generating a new execution plan rather than reusing the previous saved plan

This reinforced the importance of understanding Terraform state management and cloud service quotas when troubleshooting infrastructure deployments.