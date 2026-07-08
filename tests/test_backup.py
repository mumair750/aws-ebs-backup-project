import unittest
import boto3
from moto import mock_ec2
import json
import sys
import os

# Add scripts directory to path
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'scripts'))
from backup import lambda_handler, get_volumes_with_tags, create_snapshot, cleanup_old_snapshots

class TestBackupFunction(unittest.TestCase):
    
    @mock_ec2
    def test_get_volumes(self):
        """Test getting volumes with tags"""
        ec2 = boto3.client('ec2', region_name='us-east-1')
        
        # Create a test volume
        volume = ec2.create_volume(
            AvailabilityZone='us-east-1a',
            Size=20,
            VolumeType='gp3'
        )
        
        # Add tags
        ec2.create_tags(
            Resources=[volume['VolumeId']],
            Tags=[
                {'Key': 'Environment', 'Value': 'production'},
                {'Key': 'Test', 'Value': 'true'}
            ]
        )
        
        # Test getting volumes
        volumes = get_volumes_with_tags(ec2)
        self.assertIsInstance(volumes, list)
        
    @mock_ec2
    def test_create_snapshot(self):
        """Test snapshot creation"""
        ec2 = boto3.client('ec2', region_name='us-east-1')
        
        # Create test volume
        volume = ec2.create_volume(
            AvailabilityZone='us-east-1a',
            Size=20,
            VolumeType='gp3'
        )
        
        # Set environment variable for testing
        os.environ['PROJECT_NAME'] = 'test-project'
        
        # Create snapshot
        snapshot = create_snapshot(ec2, volume)
        
        if snapshot:
            self.assertIn('SnapshotId', snapshot)
            self.assertTrue(snapshot['SnapshotId'].startswith('snap-'))
    
    @mock_ec2
    def test_lambda_handler(self):
        """Test lambda handler"""
        os.environ['PROJECT_NAME'] = 'test-project'
        os.environ['RETENTION_DAYS'] = '7'
        
        result = lambda_handler({}, None)
        self.assertEqual(result['statusCode'], 200)
        data = json.loads(result['body'])
        self.assertIn('snapshots_created', data)

if __name__ == '__main__':
    unittest.main()