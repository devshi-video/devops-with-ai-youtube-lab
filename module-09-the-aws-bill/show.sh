#!/usr/bin/env bash
# Shows things in the cloud as a table. It prints the real aws command first, so that you can learn it.
case "$1" in
  servers)   set -- ec2 describe-instances --query 'Reservations[].Instances[].{Id:InstanceId,Name:Tags[?Key==`Name`]|[0].Value,Size:InstanceType,State:State.Name}' ;;
  disks)     set -- ec2 describe-volumes --query 'Volumes[].{Id:VolumeId,Name:Tags[?Key==`Name`]|[0].Value,GB:Size,State:State,Server:Attachments[0].InstanceId}' ;;
  addresses) set -- ec2 describe-addresses --query 'Addresses[].{Id:AllocationId,Name:Tags[?Key==`Name`]|[0].Value,Server:InstanceId}' ;;
  nat)       set -- ec2 describe-nat-gateways --query 'NatGateways[].{Id:NatGatewayId,State:State}' ;;
  doors)     set -- ec2 describe-security-group-rules --query 'SecurityGroupRules[?!IsEgress].{Group:GroupId,Port:FromPort,From:CidrIpv4}' ;;
  groups)    set -- ec2 describe-security-groups --query 'SecurityGroups[].{Id:GroupId,Name:GroupName}' ;;
  *) echo "Use: ./show.sh servers, disks, addresses, nat, doors or groups"; exit 1 ;;
esac
echo "+ aws $1 $2 --query ..."
docker compose -p quickcart-9 exec -T cli aws "$@" --output table
