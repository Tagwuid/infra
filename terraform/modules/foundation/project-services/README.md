# Project services

Enables GCP APIs required by Tagwuid. This module does not create a project or manage billing.

`serviceusage.googleapis.com` and `cloudresourcemanager.googleapis.com` may require one-time manual enablement by an organization/project administrator because the APIs needed to enable APIs must exist first.

| API | Used by |
|---|---|
| serviceusage, cloudresourcemanager | Terraform and project administration |
| iam, iamcredentials, sts | service accounts and WIF |
| compute, servicenetworking | VPC and private service access |
| run | Cloud Run services |
| artifactregistry | container images |
| secretmanager | secret names and access |
| sqladmin | Cloud SQL |
| redis | Memorystore |
| cloudtasks | async jobs |
| monitoring, logging | telemetry |
| storage | state and GCS storage |
| cloudbilling, billingbudgets | billing and budget APIs |

API services use `disable_on_destroy=false` so this module does not disable APIs during later teardown.
