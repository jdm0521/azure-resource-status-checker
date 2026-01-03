#!/usr/bin/env bash

set -euo pipefail

echo "🔍 Azure Resource Status Checker"
echo "--------------------------------"

if ! az account show >/dev/null 2>&1; then
  echo "❌ Not logged into Azure. Run 'az login' first."
  exit 1
fi

SUBSCRIPTION=$(az account show --query name -o tsv)
echo "✅ Logged into subscription: $SUBSCRIPTION"

echo ""
echo "📦 Resource Summary"

TOTAL_RESOURCES=$(az resource list --query "length([])" -o tsv)
echo "Total resources found: $TOTAL_RESOURCES"


echo ""
echo "🖥 Virtual Machine Status"

VMS=$(az vm list --query "[].name" -o tsv)

if [[ -z "$VMS" ]]; then
  echo "No virtual machines found."
else
  for vm in $VMS; do
    STATUS=$(az vm get-instance-view \
      --name "$vm" \
      --query "instanceView.statuses[?starts_with(code,'PowerState/')].displayStatus" \
      -o tsv)

    echo "$vm : $STATUS"

    if [[ "$STATUS" != "VM running" ]]; then
      echo "⚠️  Warning: $vm is not running"
    fi
  done
fi

echo ""
echo "🗄 Storage Account Status"

STORAGE_ACCOUNTS=$(az storage account list --query "[].name" -o tsv)

for sa in $STORAGE_ACCOUNTS; do
  echo "Storage Account found: $sa"
done


echo ""
echo "✅ Azure Resource Audit Complete"
echo "Timestamp: $(date)"

