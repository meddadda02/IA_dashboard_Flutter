import requests
import json

def test_analysis():
    url = "http://localhost:8000/api/analyze"
    # Create a small sample CSV
    csv_content = """date,product,revenue,region
2023-01-01,Product A,100,North
2023-01-02,Product B,200,South
2023-01-03,Product A,150,North
2023-02-01,Product A,120,North
2023-02-02,Product B,210,South
"""
    
    files = {
        'file': ('test.csv', csv_content, 'text/csv')
    }
    data = {
        'username': 'test_user',
        'fileId': '123'
    }
    
    print(f"Sending request to {url}...")
    try:
        response = requests.post(url, files=files, data=data)
        print(f"Status Code: {response.status_code}")
        print("Response Body:")
        if response.status_code == 200:
            print(json.dumps(response.json(), indent=2))
        else:
            print(response.text)
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    test_analysis()
