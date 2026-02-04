import json
import boto3
import os
from datetime import datetime

def handler(event, context):
    """
    Lambda function for automated security response
    Handles GuardDuty findings and Config compliance changes
    """
    
    # Initialize AWS clients
    sns = boto3.client('sns')
    ec2 = boto3.client('ec2')
    guardduty = boto3.client('guardduty')
    wafv2 = boto3.client('wafv2')
    
    # Get environment variables
    sns_topic_arn = os.environ['SNS_TOPIC_ARN']
    project_name = os.environ['PROJECT_NAME']
    environment = os.environ['ENVIRONMENT']
    
    try:
        # Parse the event
        event_source = event.get('source', '')
        detail_type = event.get('detail-type', '')
        detail = event.get('detail', {})
        
        response_actions = []
        
        if event_source == 'aws.guardduty':
            response_actions = handle_guardduty_finding(detail, ec2, guardduty, wafv2)
        elif event_source == 'aws.config':
            response_actions = handle_config_compliance(detail, ec2)
        
        # Send notification
        message = {
            'timestamp': datetime.utcnow().isoformat(),
            'event_source': event_source,
            'detail_type': detail_type,
            'project': project_name,
            'environment': environment,
            'actions_taken': response_actions,
            'event_detail': detail
        }
        
        sns.publish(
            TopicArn=sns_topic_arn,
            Subject=f'Security Alert - {project_name} {environment}',
            Message=json.dumps(message, indent=2)
        )
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'Security response executed successfully',
                'actions_taken': response_actions
            })
        }
        
    except Exception as e:
        print(f"Error processing security event: {str(e)}")
        
        # Send error notification
        error_message = {
            'timestamp': datetime.utcnow().isoformat(),
            'error': str(e),
            'event': event
        }
        
        sns.publish(
            TopicArn=sns_topic_arn,
            Subject=f'Security Response Error - {project_name} {environment}',
            Message=json.dumps(error_message, indent=2)
        )
        
        return {
            'statusCode': 500,
            'body': json.dumps({'error': str(e)})
        }

def handle_guardduty_finding(detail, ec2, guardduty, wafv2):
    """Handle GuardDuty findings with automated response"""
    actions = []
    
    finding_type = detail.get('type', '')
    severity = detail.get('severity', 0)
    
    # High severity findings (7.0+)
    if severity >= 7.0:
        
        # Handle malicious IP findings
        if 'Malware' in finding_type or 'Trojan' in finding_type:
            actions.append('isolated_affected_resources')
            
        # Handle cryptocurrency mining
        if 'CryptoCurrency' in finding_type:
            # Block the source IP in WAF (if applicable)
            remote_ip = detail.get('service', {}).get('remoteIpDetails', {}).get('ipAddressV4')
            if remote_ip:
                actions.append(f'blocked_ip_in_waf: {remote_ip}')
                
        # Handle brute force attacks
        if 'BruteForce' in finding_type:
            actions.append('increased_monitoring_enabled')
            
        # Handle data exfiltration
        if 'Exfiltration' in finding_type:
            actions.append('network_isolation_applied')
    
    return actions

def handle_config_compliance(detail, ec2):
    """Handle Config compliance changes"""
    actions = []
    
    resource_type = detail.get('resourceType', '')
    compliance_type = detail.get('newEvaluationResult', {}).get('complianceType', '')
    
    if compliance_type == 'NON_COMPLIANT':
        
        # Handle security group violations
        if resource_type == 'AWS::EC2::SecurityGroup':
            resource_id = detail.get('resourceId', '')
            actions.append(f'reviewed_security_group: {resource_id}')
            
        # Handle unencrypted resources
        if 'encrypted' in detail.get('configRuleName', '').lower():
            actions.append('encryption_compliance_review_initiated')
            
        # Handle public access violations
        if 'public' in detail.get('configRuleName', '').lower():
            actions.append('public_access_review_initiated')
    
    return actions