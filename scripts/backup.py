import boto3
import os
import json
import datetime
import logging
from typing import List, Dict

# Setup logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    """
    Lambda handler for EBS backup automation
    """
    logger.info(f"Backup job started at {datetime.datetime.now()}")
    
    try:
        # Initialize AWS clients
        ec2 = boto3.client('ec2')
        
        # Get all volumes with our project tags
        volumes = get_volumes_with_tags(ec2)
        logger.info(f"Found {len(volumes)} volumes to backup")
        
        # Create snapshots
        snapshots_created = []
        for volume in volumes:
            snapshot = create_snapshot(ec2, volume)
            if snapshot:
                snapshots_created.append(snapshot)
                logger.info(f"Created snapshot {snapshot['SnapshotId']} for volume {volume['VolumeId']}")
        
        # Cleanup old snapshots (retention policy)
        cleanup_old_snapshots(ec2, int(os.environ.get('RETENTION_DAYS', 30)))
        
        logger.info(f"Backup completed. Created {len(snapshots_created)} snapshots")
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'Backup completed successfully',
                'snapshots_created': len(snapshots_created),
                'timestamp': datetime.datetime.now().isoformat()
            })
        }
        
    except Exception as e:
        logger.error(f"Backup failed: {str(e)}")
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': str(e),
                'timestamp': datetime.datetime.now().isoformat()
            })
        }

def get_volumes_with_tags(ec2):
    """
    Get all EBS volumes with project tags
    """
    try:
        response = ec2.describe_volumes(
            Filters=[
                {'Name': 'tag:Environment', 'Values': ['production']},
                {'Name': 'status', 'Values': ['in-use', 'available']}
            ]
        )
        return response['Volumes']
    except Exception as e:
        logger.error(f"Error getting volumes: {str(e)}")
        return []

def create_snapshot(ec2, volume):
    """
    Create a snapshot from an EBS volume with proper tags
    """
    try:
        project_name = os.environ.get('PROJECT_NAME', 'ebs-backup')
        timestamp = datetime.datetime.now().strftime('%Y-%m-%d-%H-%M')
        
        # Create snapshot
        snapshot = ec2.create_snapshot(
            VolumeId=volume['VolumeId'],
            Description=f'Automated backup for {project_name} at {timestamp}',
            TagSpecifications=[
                {
                    'ResourceType': 'snapshot',
                    'Tags': [
                        {'Key': 'Name', 'Value': f'{project_name}-snapshot-{timestamp}'},
                        {'Key': 'CreatedBy', 'Value': 'Lambda-backup'},
                        {'Key': 'Environment', 'Value': 'production'},
                        {'Key': 'VolumeId', 'Value': volume['VolumeId']},
                        {'Key': 'CreationDate', 'Value': timestamp},
                        {'Key': 'RetentionDays', 'Value': os.environ.get('RETENTION_DAYS', '30')}
                    ]
                }
            ]
        )
        
        return snapshot
        
    except Exception as e:
        logger.error(f"Error creating snapshot for volume {volume['VolumeId']}: {str(e)}")
        return None

def cleanup_old_snapshots(ec2, retention_days):
    """
    Delete snapshots older than retention period
    """
    try:
        cutoff_date = datetime.datetime.now() - datetime.timedelta(days=retention_days)
        
        # Get all snapshots created by our backup
        response = ec2.describe_snapshots(
            Filters=[
                {'Name': 'tag:CreatedBy', 'Values': ['Lambda-backup']},
                {'Name': 'status', 'Values': ['completed']}
            ],
            OwnerIds=['self']
        )
        
        deleted_count = 0
        for snapshot in response['Snapshots']:
            # Check creation date
            snapshot_date = snapshot['StartTime'].replace(tzinfo=None)
            
            if snapshot_date < cutoff_date:
                # Check if there are newer snapshots from same volume
                if not has_newer_snapshot(ec2, snapshot):
                    ec2.delete_snapshot(SnapshotId=snapshot['SnapshotId'])
                    deleted_count += 1
                    logger.info(f"Deleted old snapshot: {snapshot['SnapshotId']}")
        
        logger.info(f"Deleted {deleted_count} old snapshots")
        
    except Exception as e:
        logger.error(f"Error cleaning up snapshots: {str(e)}")

def has_newer_snapshot(ec2, snapshot):
    """
    Check if there is a newer snapshot for the same volume
    """
    try:
        volume_id = None
        # Get volume ID from tags
        for tag in snapshot.get('Tags', []):
            if tag['Key'] == 'VolumeId':
                volume_id = tag['Value']
                break
        
        if not volume_id:
            return False
        
        # Check for newer snapshots
        response = ec2.describe_snapshots(
            Filters=[
                {'Name': 'tag:VolumeId', 'Values': [volume_id]},
                {'Name': 'status', 'Values': ['completed']}
            ],
            OwnerIds=['self']
        )
        
        newer_snapshots = [s for s in response['Snapshots'] 
                          if s['StartTime'].replace(tzinfo=None) > snapshot['StartTime'].replace(tzinfo=None)]
        
        return len(newer_snapshots) > 0
        
    except Exception as e:
        logger.error(f"Error checking newer snapshots: {str(e)}")
        return False

# For local testing
if __name__ == "__main__":
    result = lambda_handler({}, None)
    print(json.dumps(result, indent=2))