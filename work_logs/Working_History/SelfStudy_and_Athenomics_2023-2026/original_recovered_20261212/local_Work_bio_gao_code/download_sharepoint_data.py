import sys
import os
import re
import urllib.request

def download_sharepoint(url, output):
    # 1. 修改 URL 确保触发直接下载逻辑
    if 'download=1' not in url:
        if '?' in url:
            url += '&download=1'
        else:
            url += '?download=1'
    
    print(f"正在建立连接: {url}")
    
    # 2. 模拟浏览器 Header
    headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
    }
    
    try:
        req = urllib.request.Request(url, headers=headers)
        with urllib.request.urlopen(req) as response:
            # 检查是否被重定向到真实的物理地址
            final_url = response.geturl()
            print(f"获取真实地址: {final_url}")
            
            # 开始下载
            print(f"开始写入文件: {output} ...")
            with open(output, 'wb') as f:
                # 分块读取，每块 1MB，适合大数据
                while True:
                    chunk = response.read(1024 * 1024)
                    if not chunk:
                        break
                    f.write(chunk)
                    sys.stdout.write('.')
                    sys.stdout.flush()
        print("\n下载完成！")
    except Exception as e:
        print(f"\n错误: {e}")

### 示例用法, 注意修改下载链接和输出文件名
if __name__ == "__main__":
    target_url = "https://athenomics0.sharepoint.com/:f:/g/IgCbwo0u5HKgSKTmEmuetjBBAdhu5JHNESAxwUKvH9COrh4?e=FOewJx"
    out_file = "/Work_bio/gao/download/2026_02_05_mRNA_lncRNA_raw_data.zip"
    download_sharepoint(target_url, out_file)