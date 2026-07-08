# EBS Volumes for each instance
resource "aws_ebs_volume" "backup_volumes" {
  count             = var.instance_count * var.volumes_per_instance
  availability_zone = var.availability_zones[floor(count.index / var.volumes_per_instance) % length(var.availability_zones)]
  size              = 20
  type              = "gp3"
  encrypted         = true

  tags = {
    Name        = "${var.project_name}-volume-${count.index + 1}"
    Environment = var.environment
    InstanceID  = floor(count.index / var.volumes_per_instance) + 1
    VolumeIndex = (count.index % var.volumes_per_instance) + 1
  }
}

# Attach volumes to instances
resource "aws_volume_attachment" "backup_attachments" {
  count       = var.instance_count * var.volumes_per_instance
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.backup_volumes[count.index].id
  instance_id = aws_instance.backup_instances[floor(count.index / var.volumes_per_instance)].id

  # Prevent destruction if something goes wrong
  skip_destroy = true
}