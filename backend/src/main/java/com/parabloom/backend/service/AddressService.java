package com.parabloom.backend.service;

import com.parabloom.backend.dto.UserDtos.AddressDto;
import com.parabloom.backend.dto.UserDtos.AddressRequest;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.model.Address;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.AddressRepository;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AddressService {

    private final AddressRepository addressRepository;

    public AddressService(AddressRepository addressRepository) {
        this.addressRepository = addressRepository;
    }

    @Transactional(readOnly = true)
    public List<AddressDto> list(User user) {
        return addressRepository.findByUserIdOrderByIdAsc(user.getId()).stream()
                .map(AddressDto::from)
                .toList();
    }

    @Transactional(readOnly = true)
    public AddressDto get(User user, Long id) {
        return AddressDto.from(findOwned(user, id));
    }

    @Transactional
    public AddressDto create(User user, AddressRequest request) {
        Address address = new Address();
        address.setUserId(user.getId());
        apply(address, request);
        return AddressDto.from(addressRepository.save(address));
    }

    @Transactional
    public AddressDto update(User user, Long id, AddressRequest request) {
        Address address = findOwned(user, id);
        apply(address, request);
        return AddressDto.from(addressRepository.save(address));
    }

    @Transactional
    public void delete(User user, Long id) {
        addressRepository.delete(findOwned(user, id));
    }

    private Address findOwned(User user, Long id) {
        return addressRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Adresse introuvable"));
    }

    private static void apply(Address address, AddressRequest request) {
        address.setLabel(request.label().trim());
        address.setStreet(request.street().trim());
        address.setCity(request.city().trim());
        address.setPhone(request.phone().trim());
        address.setLatitude(request.latitude());
        address.setLongitude(request.longitude());
    }
}
