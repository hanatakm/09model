package com.model2.mvc.service.product.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import com.model2.mvc.common.Search;
import com.model2.mvc.common.util.FileUploadUtil;
import com.model2.mvc.service.domain.Product;
import com.model2.mvc.service.product.ProductService;
import com.model2.mvc.service.product.dao.ProductDao;

@Service("productServiceImpl")
public class ProductServiceImpl implements ProductService {

    @Autowired
    private ProductDao productDao;

    @Override
    public void addProduct(Product product) throws Exception {
        productDao.insertProduct(product);
    }

    @Override
    public Product getProduct(int prodNo) throws Exception {
        return productDao.findProduct(prodNo);
    }

    @Override
    public List<Product> findProduct(String prodNoKeyword) throws Exception {
        return productDao.findProduct(prodNoKeyword);
    }

    @Override
    public void updateProduct(Product product) throws Exception {
        productDao.updateProduct(product);
    }

    @Override
    public Map<String, Object> getProductList(Search search) throws Exception {
        List<Product> list = productDao.getProductList(search);
        int total = productDao.getTotalCount(search);
        Map<String,Object> map = new HashMap<>();
        map.put("list", list);
        map.put("totalCount", total);
        return map;
    }
    
 // ProductServiceImpl.java
    @Override
    public void removeProduct(int prodNo) throws Exception {
        productDao.removeProduct(prodNo);
    }
    
    // ===== 3장 업로드 지원 =====
    @Override @Transactional(rollbackFor = Exception.class)
    public void addProductWithFiles(Product p,
                                    MultipartFile f1,
                                    MultipartFile f2,
                                    MultipartFile f3,
                                    HttpServletRequest req) throws Exception {
        if (f1 != null && !f1.isEmpty()) p.setImageFile( FileUploadUtil.save(f1, req) );
        if (f2 != null && !f2.isEmpty()) p.setImageFile2(FileUploadUtil.save(f2, req) );
        if (f3 != null && !f3.isEmpty()) p.setImageFile3(FileUploadUtil.save(f3, req) );
        addProduct(p); // SEQ로 prodNo 세팅되는 기존 로직 재사용
    }

    @Override @Transactional(rollbackFor = Exception.class)
    public void updateProductWithFiles(Product p,
                                       MultipartFile f1,
                                       MultipartFile f2,
                                       MultipartFile f3,
                                       String old1, String old2, String old3,
                                       HttpServletRequest req) throws Exception {
        // 새 파일 있으면 저장 + 교체, 없으면 그대로 두기
        if (f1 != null && !f1.isEmpty()) {
            String rel = FileUploadUtil.save(f1, req);
            p.setImageFile(rel);
            FileUploadUtil.deleteIfExists(old1, req);
        }
        if (f2 != null && !f2.isEmpty()) {
            String rel = FileUploadUtil.save(f2, req);
            p.setImageFile2(rel);
            FileUploadUtil.deleteIfExists(old2, req);
        }
        if (f3 != null && !f3.isEmpty()) {
            String rel = FileUploadUtil.save(f3, req);
            p.setImageFile3(rel);
            FileUploadUtil.deleteIfExists(old3, req);
        }
        updateProduct(p);
    }
}