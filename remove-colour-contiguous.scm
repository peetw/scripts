; Place a link to this script in ~/.gimp-x.x/scripts/
(define (remove-colour-contiguous filename output x y threshold operation antialias feather feather-radius-x feather-radius-y sample-merged select-transparent select-criterion)
  (let* 
    ; Load image
    (
    (image (car (gimp-file-load RUN-NONINTERACTIVE filename filename)))
    (drawable (car (gimp-image-get-active-layer image)))
    )
    
    ; Select contiguous colour region based on input args
    (gimp-fuzzy-select-full drawable x y threshold operation antialias feather feather-radius-x feather-radius-y sample-merged select-transparent select-criterion)
    
    ; Delete selection
    (gimp-edit-fill drawable WHITE-FILL)
    
    ; Save image
    (gimp-file-save RUN-NONINTERACTIVE image drawable output output)
    
    ; Clean up
    (gimp-image-delete image)
  )
)
