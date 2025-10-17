import os

current_dir = os.getcwd()
file_list = os.listdir(current_dir)
print(file_list)

# open the file you want

# extract the file content in a data structure
import re
import os

def analyze_timing_report(file_path):
    """
    Parses the timing report to find the number of violated paths and
    calculate the average depth of paths with the least positive slack.
    """
    violated_paths_count = 0
    paths_data = []

    try:
        with open(file_path, 'r') as f:
            content = f.read()
    except FileNotFoundError:
        print(f"Error: The file '{file_path}' was not found.")
        return

    # Split the report into individual path reports.
    # Each path report starts with "Startpoint:".
    path_reports = content.split('Startpoint:')[1:]

    for report in path_reports:
        # --- Question 1: Count violated paths ---
        if 'slack (VIOLATED)' in report:
            violated_paths_count += 1
            
        # --- Prepare for Question 2 ---
        slack_value = None
        unique_gates = set()

        lines = report.split('\n')
        
        # Extract slack value from the report block
        for line in lines:
            if line.strip().startswith('slack ('):
                match = re.search(r'(-?\d+\.\d+)', line)
                if match:
                    slack_value = float(match.group(1))
                    break
        
        # Count unique gates if slack was found
        if slack_value is not None:
            for line in lines:
                # A gate instance name is identified by a 'U' followed by digits.
                # This regex captures the full hierarchical name of the gate instance.
                match = re.search(r'([\w/]+/U\d+)/', line)
                if match:
                    unique_gates.add(match.group(1))
                # Capture top-level gates
                elif line.strip().startswith('U') and '/' in line:
                     match = re.search(r'(U\d+)/', line)
                     if match:
                         unique_gates.add(match.group(1))

            paths_data.append({'slack': slack_value, 'gates': len(unique_gates)})

    # --- Process for Question 2 ---
    # Find the smallest positive slack
    positive_slacks = [p['slack'] for p in paths_data if p['slack'] > 0]
    if not positive_slacks:
        min_positive_slack = None
        avg_depth = "N/A (No paths with positive slack)"
    else:
        min_positive_slack = min(positive_slacks)
        
        # Get all paths with that slack (using a tolerance for float comparison)
        paths_with_min_slack = [p for p in paths_data if abs(p['slack'] - min_positive_slack) < 1e-9]
        
        # Calculate average depth
        if paths_with_min_slack:
            total_gates = sum(p['gates'] for p in paths_with_min_slack)
            avg_depth = total_gates / len(paths_with_min_slack)
        else:
            avg_depth = "N/A"
            
    print(f"1. Number of violated paths: {violated_paths_count}")
    print(f"2. Smallest positive slack found: {min_positive_slack}")
    if isinstance(avg_depth, float):
        print(f"   Average gate depth for this slack: {avg_depth:.2f}")
    else:
        print(f"   Average gate depth: {avg_depth}")

# --- Main execution ---
file_name = 'full_paths.max.rpt'
if os.path.exists(file_name):
    analyze_timing_report(file_name)
else:
    print(f"File '{file_name}' not found in the current directory.")
    print("Please make sure the timing report is in the same folder as the script.")
# analyze the data
# 1. How many paths have negative slack (violated path)?

# 2. What is the average depth(or number of gates) on paths with the least positive slack?
#   - Notice the difference between an instance name vs. a net name

### Optional questions, please answer as much as you know without the use of the internet 

# 3. What is the frequency of this design running at? From the timing perspective is there room to push for higher performance?

# 4. The presented timing report is from the signoff stage of the design (after routing), what is the first thing you noticed that is wrong with this report?

# 5. How would you resolve problem 4? You should also reconsider problem 3 

# remember to close the file especially when you are writing to it
