
clear;clc;close all;

%% 1. 读取输入图像
src = imread('test_digit.jpg');
figure('Name','原始图像');
imshow(src);title('原始输入图像');

%% 2. 图像预处理
% 彩色转灰度
I_gray = rgb2gray(src);
% 高斯滤波抑制噪声
I_filter = imgaussfilt(I_gray,1);
% Otsu自动阈值二值化
level = graythresh(I_filter);
I_bw = imbinarize(I_filter,level);
% 反相，使数字为白色前景
I_bw = ~I_bw;
% 去除面积较小的噪点
I_bw = bwareaopen(I_bw,20);

% 预处理结果可视化
figure('Name','预处理流程');
subplot(2,2,1);imshow(I_gray);title('灰度图像');
subplot(2,2,2);imshow(I_filter);title('高斯滤波图像');
subplot(2,2,3);imshow(I_bw);title('二值化图像');

%% 3. 数字区域裁剪与归一化
stats = regionprops(I_bw,'BoundingBox','Area');
% 选取面积最大的连通域作为数字目标
[~,maxidx] = max([stats.Area]);
bbox = stats(maxidx).BoundingBox;
% 裁剪数字区域
digit_roi = imcrop(I_bw,bbox);
% 统一缩放至28×28标准尺寸
digit_roi = imresize(digit_roi,[28,28]);
subplot(2,2,4);imshow(digit_roi);title('归一化数字区域');

%% 4. 自建0~9标准模板，无需digits.mat
template_set = cell(1,10);
for num = 0:9
    img = ones(28,28);
    switch num
        case 0
            img(6:22,6:22) = 0;
            img(8:20,8:20) = 1;
        case 1
            img(6:22,14:16)=0;
        case 2
            img(6:12,6:22)=0;
            img(12:22,14:22)=0;
            img(14:18,6:14)=0;
        case 3
            img(6:12,6:22)=0;
            img(12:18,6:22)=0;
            img(18:22,6:22)=0;
        case 4
            img(6:14,6:10)=0;
            img(6:22,14:22)=0;
            img(12:16,6:22)=0;
        case 5
            img(6:12,6:22)=0;
            img(12:18,6:10)=0;
            img(18:22,6:22)=0;
        case 6
            img(6:12,6:22)=0;
            img(12:22,6:10)=0;
            img(12:22,14:22)=0;
        case 7
            img(6:12,6:22)=0;
            img(12:22,14:22)=0;
        case 8
            img(6:22,6:22)=0;
            img(8:14,8:20)=1;
            img(14:20,8:20)=1;
        case 9
            img(6:18,6:22)=0;
            img(18:22,6:22)=0;
            img(8:14,8:20)=1;
    end
    template_set{num+1} = img;
end

%% 5. 归一化互相关模板匹配
max_score = -inf;
result_num = 0;
for idx = 1:10
    corr_map = normxcorr2(digit_roi,template_set{idx});
    match_score = max(corr_map(:));
    if match_score > max_score
        max_score = match_score;
        result_num = idx - 1;
    end
end

%% 6. 识别结果输出与标注
fprintf('最终识别结果：数字 %d\n',result_num);
figure('Name','识别结果');
imshow(src);
title(['识别结果：数字 ',num2str(result_num)]);
% 在原图上绘制数字检测框
rectangle('Position',bbox,'EdgeColor','green','LineWidth',2);
