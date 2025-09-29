package com.model2.mvc.service.product.dao.impl;

import java.util.List;

import org.apache.ibatis.session.SqlSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.model2.mvc.common.Search;
import com.model2.mvc.service.domain.Product;
import com.model2.mvc.service.product.dao.ProductDao;

@Repository("productDao")
public class ProductDaoImpl implements ProductDao {

    @Autowired
    private SqlSession sqlSession;

    @Override
    public void insertProduct(Product product) throws Exception {
        sqlSession.insert("ProductMapper.addProduct", product);
    }

    @Override
    public Product findProduct(int prodNo) throws Exception {
        return sqlSession.selectOne("ProductMapper.getProduct", prodNo);
    }

    @Override
    public List<Product> findProduct(String prodNoKeyword) throws Exception {
        return sqlSession.selectList("ProductMapper.findProduct", prodNoKeyword);
    }

    @Override
    public void updateProduct(Product product) throws Exception {
        sqlSession.update("ProductMapper.updateProduct", product);
    }

    @Override
    public List<Product> getProductList(Search search) throws Exception {
        return sqlSession.selectList("ProductMapper.getProductList", search);
    }

    @Override
    public int getTotalCount(Search search) throws Exception {
        return sqlSession.selectOne("ProductMapper.getTotalCount", search);
    }

    @Override
    public void removeProduct(int prodNo) throws Exception {
        sqlSession.delete("ProductMapper.removeProduct", prodNo);
    }
}
