function [images, catnames, imnames, stimorder, isrep] = genconditions(mainfoldername, subfoldernames, frac1back)


count = 1;
for sid = 1:length(subfoldernames)
    f = dir([mainfoldername filesep subfoldernames{sid} filesep '*.png']);
    if isempty(f)
        f = dir([mainfoldername filesep subfoldernames{sid} filesep '*.jpg']);
    end
    nimgs = length(f);
    n1back = round(nimgs*frac1back);
    nbackids = randperm(nimgs,n1back);
    
    for fid = 1:nimgs
        bigimg = imread([mainfoldername filesep subfoldernames{sid} filesep f(fid).name]);
        resizeimg = imresize(bigimg, [500,500]);
        images{count,1} = resizeimg;
        stimorder{count,1} = count;
        catnames{count,1} = subfoldernames{sid};
        imnames{count,1} = f(fid).name;
        isrep{count,1} = 0;
        if ismember(fid, nbackids)
            stimorder{count,1} = [stimorder{count,1}; count];
            isrep{count,1} = [isrep{count,1}; 1];
        end
        count = count+1;
    end
end

% randomize the stimuli
nallimages = length(images);
idx = randperm(nallimages);

stimorder = stimorder(idx);
stimorder = cell2mat(stimorder);
isrep = isrep(idx);
isrep = cell2mat(isrep);

end






