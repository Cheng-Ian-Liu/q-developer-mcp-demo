MIME-Version: 1.0
Content-Type: multipart/mixed; boundary="==BOUNDARY=="

--==BOUNDARY==
Content-Type: text/x-shellscript; charset="us-ascii"


#!/bin/bash

set -o xtrace

# Download the script from S3
aws s3 cp s3://mwc25-netauto-repo/scripts/multusUserData-free5gc.sh /tmp/multusUserData.sh
chmod +x /tmp/multusUserData.sh

# Execute the script with parameters
/tmp/multusUserData.sh "${subnet_ids}" "${sec_grp_ids}" "${region}"

--==BOUNDARY==--
