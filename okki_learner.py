#!/usr/bin/env python3
"""
OKKI / Alibaba 学习爬虫
收集产品信息、定价、功能
"""

import requests
from bs4 import BeautifulSoup
import json
import time
from datetime import datetime

class OKKILearner:
    def __init__(self):
        self.session = requests.Session()
        self.session.headers.update({
            'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
        })
        self.results = {
            'okkicrm': {},
            'okkishops': {},
            'aireach': {},
            'alibaba': {},
            'timestamp': datetime.now().isoformat(),
            'token_usage': 0,
            'pages_scraped': 0
        }
    
    def fetch(self, url, retries=3):
        """获取网页内容"""
        for i in range(retries):
            try:
                response = self.session.get(url, timeout=30)
                response.raise_for_status()
                self.results['token_usage'] += len(response.text) // 4  # 估算token
                self.results['pages_scraped'] += 1
                return response.text
            except Exception as e:
                print(f"❌ 获取失败 ({i+1}/{retries}): {url}")
                time.sleep(2)
        return None
    
    def search_okki(self):
        """搜索OKKI相关信息"""
        print("=== 搜索 OKKI CRM ===")
        
        # OKKI 官网
        urls = [
            "https://www.okki.com",
            "https://www.okki.com/products/crm",
            "https://www.okki.com/products/shops",
            "https://www.okki.com/products/aireach"
        ]
        
        for url in urls:
            print(f"📖 学习: {url}")
            html = self.fetch(url)
            if html:
                soup = BeautifulSoup(html, 'html.parser')
                # 提取标题和关键信息
                title = soup.find('title')
                if title:
                    print(f"   标题: {title.text}")
        
        # 阿里巴巴国际站
        print("\n=== 搜索阿里巴巴国际站 ===")
        url = "https://www.alibaba.com"
        html = self.fetch(url)
        if html:
            soup = BeautifulSoup(html, 'html.parser')
            title = soup.find('title')
            if title:
                print(f"   标题: {title.text}")
    
    def save_results(self):
        """保存学习成果"""
        output_file = '/root/.openclaw/workspace/okki_research_results.json'
        with open(output_file, 'w', encoding='utf-8') as f:
            json.dump(self.results, f, ensure_ascii=False, indent=2)
        print(f"\n✅ 学习成果已保存: {output_file}")
        print(f"📊 爬取页面数: {self.results['pages_scraped']}")
        print(f"📊 估算Token消耗: {self.results['token_usage']}")

if __name__ == '__main__':
    learner = OKKILearner()
    learner.search_okki()
    learner.save_results()
    print("\n🎉 初步学习完成！")
