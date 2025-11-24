function make_subj_order(subjID)

%load images
COND_NAMES ={'beaver', 'dolphin', 'eagle', 'lion',...
             'carrot', 'grapefruit', 'lemon', 'pumpkin',...
             'cello', 'guitar', 'organ', 'trumpet',...
             'chainsaw', 'crowbar', 'hammer', 'shovel'};

mainfoldername = './imgs';
subfoldernames = COND_NAMES;
frac1back = 0;

[images, catnames, imnames, stimorder, isrep] = genconditions(mainfoldername, subfoldernames, frac1back);

fprintf('I have read %d images \n', length(imnames));

passive_ids = randsample(12,6);
passive_run1 = randsample(passive_ids, 3);
passive_run2 = setdiff(passive_ids, passive_run1);

prod_ids = randsample(12,12);
prod_run1 = randsample(prod_ids, 3);
prod_left = setdiff(prod_ids, prod_run1);
prod_run2 = randsample(prod_left, 3);
prod_left = setdiff(prod_left, prod_run2);
prod_run3 = randsample(prod_left, 3);
prod_run4 = setdiff(prod_left, prod_run3);

imgs = {};
names = {};

for passid=1:2

    if passid == 1
        ids = passive_run1;
    else
        ids = passive_run2;
    end

    run_img_ids = {};
    for catid=1:16
        offset = (catid-1)*12;
        for idnum=1:3
            id = ids(idnum);
            run_img_ids{end+1} = id+offset;
        end
    end
    run_img_ids = run_img_ids';
    run_img_ids = cell2mat(run_img_ids);

    run_imgs = images(run_img_ids);
    run_imgs_names = imnames(run_img_ids);

    idx = randperm(48);
    run_imgs = run_imgs(idx);
    run_imgs_names = run_imgs_names(idx);

    for imgnum=1:48
        imgs{imgnum,passid} = run_imgs{imgnum};
        names{imgnum,passid} = run_imgs_names{imgnum};
    end
end

for prodid=1:4

    if prodid == 1
        ids = prod_run1;
    elseif prodid == 2
        ids = prod_run2;
    elseif prodid == 3
        ids = prod_run3;
    else
        ids = prod_run4;
    end

    run_img_ids = {};
    for catid=1:16
        offset = (catid-1)*12;
        for idnum=1:3
            id = ids(idnum);
            run_img_ids{end+1} = id+offset;
        end
    end
    run_img_ids = run_img_ids';
    run_img_ids = cell2mat(run_img_ids);

    run_imgs = images(run_img_ids);
    run_imgs_names = imnames(run_img_ids);

    idx = randperm(48);
    run_imgs = run_imgs(idx);
    run_imgs_names = run_imgs_names(idx);

    for imgnum=1:48
        imgs{imgnum,prodid+2} = run_imgs{imgnum};
        names{imgnum,prodid+2} = run_imgs_names{imgnum};
    end

end

subj_stims.imgs = imgs;
subj_stims.names = names;
filename = [subjID '_images.mat'];
save(['./subj_imgs' filesep filename], 'subj_stims');

end

