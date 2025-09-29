package com.model2.mvc.service.product.dao;

import java.util.List;
import com.model2.mvc.common.Search;
import com.model2.mvc.service.domain.Product;

public interface ProductDao {

    void insertProduct(Product product) throws Exception;

    Product findProduct(int prodNo) throws Exception;

    List<Product> findProduct(String prodNoKeyword) throws Exception;

    void updateProduct(Product product) throws Exception;

    List<Product> getProductList(Search search) throws Exception;

    int getTotalCount(Search search) throws Exception;

    void removeProduct(int prodNo) throws Exception;
}
