"""Makes the practice cloud of QuickCart, as it is on the day of the ticket. Then it switches on the check of the rights."""
import json
import urllib.request

import boto3

CLOUD = "http://localhost:5000"
boto = boto3.Session("practice", "practice", region_name="ap-south-1")
ec2, s3, iam = (boto.client(name, endpoint_url=CLOUD) for name in ("ec2", "s3", "iam"))
ZONE = "ap-south-1a"

def tags(kind, **values): return [{"ResourceType": kind, "Tags": [{"Key": k, "Value": v} for k, v in values.items()]}] if values else []

def server(size, disk, group, **values):
    image = ec2.describe_images(Filters=[{"Name": "architecture", "Values": ["x86_64"]}])["Images"][0]["ImageId"]
    made = ec2.run_instances(ImageId=image, InstanceType=size, MinCount=1, MaxCount=1, SecurityGroupIds=[group], SubnetId=subnet, TagSpecifications=tags("instance", **values),
                             BlockDeviceMappings=[{"DeviceName": "/dev/sda1", "Ebs": {"VolumeSize": disk, "VolumeType": "gp3", "DeleteOnTermination": False}}])["Instances"][0]["InstanceId"]
    address = ec2.allocate_address(Domain="vpc", TagSpecifications=tags("elastic-ip", **values))
    ec2.associate_address(InstanceId=made, AllocationId=address["AllocationId"])
    return made

network = ec2.describe_vpcs()["Vpcs"][0]["VpcId"]
subnet = next(s["SubnetId"] for s in ec2.describe_subnets()["Subnets"] if s["AvailabilityZone"] == ZONE)

def doors(name, text, *ports):
    group = ec2.create_security_group(GroupName=name, Description=text, VpcId=network)["GroupId"]
    for port in ports: ec2.authorize_security_group_ingress(GroupId=group, IpPermissions=[{"IpProtocol": "tcp", "FromPort": port, "ToPort": port, "IpRanges": [{"CidrIp": "0.0.0.0/0"}]}])
    return group

# What QuickCart needs. Sunita made it, and wrote her name on it
shop = server("t3.medium", 30, doors("shop-doors", "Doors of the shop server", 443, 22), Name="quickcart-shop", Owner="Sunita")
for volume in ec2.describe_volumes()["Volumes"]: ec2.create_tags(Resources=[volume["VolumeId"]], Tags=[{"Key": "Name", "Value": "shop-disk"}, {"Key": "Owner", "Value": "Sunita"}])
ec2.create_volume(Size=50, AvailabilityZone=ZONE, VolumeType="gp3", TagSpecifications=tags("volume", Name="order-backup", Owner="Sunita", Note="Copy of all orders. Do not delete"))

# What Ravi made on the first day of last month, to test a bigger server. Without a name
test = server("m5.xlarge", 30, doors("launch-wizard-1", "launch-wizard-1 created", 22))
ec2.stop_instances(InstanceIds=[test])
ec2.create_nat_gateway(SubnetId=subnet, AllocationId=ec2.allocate_address(Domain="vpc")["AllocationId"])

# The invoices of our customers
s3.create_bucket(Bucket="quickcart-invoices", CreateBucketConfiguration={"LocationConstraint": "ap-south-1"})
s3.put_object(Bucket="quickcart-invoices", Key="invoice-1001.txt", Body="QuickCart invoice 1001\nShreya, 12 Practice Street, Pune\nNotebook x 1   65\nDelivery       20\nTotal          85 rupees\n")
s3.put_bucket_policy(Bucket="quickcart-invoices", Policy=json.dumps({"Version": "2012-10-17", "Statement": [{"Effect": "Allow", "Principal": "*", "Action": "s3:GetObject", "Resource": "arn:aws:s3:::quickcart-invoices/*"}]}))

# The users. "you" may do everything in this practice cloud. "ai-reader" may only look
def user(name, rights):
    iam.create_user(UserName=name); iam.put_user_policy(UserName=name, PolicyName="rights", PolicyDocument=json.dumps({"Version": "2012-10-17", "Statement": [rights]}))
    key = iam.create_access_key(UserName=name)["AccessKey"]
    return f"[default]\naws_access_key_id = {key['AccessKeyId']}\naws_secret_access_key = {key['SecretAccessKey']}\n"

with open("/keys/you/credentials", "w") as file: file.write(user("you", {"Effect": "Allow", "Action": "*", "Resource": "*"}))
with open("/keys/ai/credentials", "w") as file: file.write(user("ai-reader", json.load(open("/lab/cloud/ai-reader.json"))))
urllib.request.urlopen(urllib.request.Request(CLOUD + "/moto-api/reset-auth", b"0", {"Content-Type": "text/plain"}))      # from now on, each question needs the right key
print("The practice cloud is ready.")
