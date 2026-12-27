--霊塞術師 チョウサイ
-- 效果：
-- ①：只要这张卡在怪兽区域存在，双方不能把墓地的魔法·陷阱卡的效果发动。
-- ②：这张卡从场上送去墓地的场合，以对方墓地1张魔法·陷阱卡为对象才能发动。那张卡除外。
function c38412161.initial_effect(c)
	-- ①：只要这张卡在怪兽区域存在，双方不能把墓地的魔法·陷阱卡的效果发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(1,1)
	e1:SetValue(c38412161.actlimit)
	c:RegisterEffect(e1)
	-- ②：这张卡从场上送去墓地的场合，以对方墓地1张魔法·陷阱卡为对象才能发动。那张卡除外。（【脚本缺陷/YGO402】效果e2未设置e2:SetCategory(CATEGORY_REMOVE)，虽在remtg中设置了SetOperationInfo，但直接检查Effect.IsHasCategory等判定会漏判）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(38412161,0))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCondition(c38412161.remcon)
	e2:SetTarget(c38412161.remtg)
	e2:SetOperation(c38412161.remop)
	c:RegisterEffect(e2)
end
-- e1的发动限制判定函数：禁止发动卡片位置在墓地的魔法·陷阱卡的效果。
function c38412161.actlimit(e,re,tp)
	return re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and re:GetHandler():IsLocation(LOCATION_GRAVE)
end
-- e2的发动条件：确认这张卡送去墓地前的位置在场上。
function c38412161.remcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- e2的除外对象过滤函数：筛选可以被除外的魔法·陷阱卡。
function c38412161.remfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToRemove()
end
-- e2的目标函数：检查并从对方墓地选择1张符合条件的魔法·陷阱卡作为对象。
function c38412161.remtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and c38412161.remfilter(chkc) end
	-- 发动检查：确认对方墓地存在至少1张符合条件的取对象魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingTarget(c38412161.remfilter,tp,0,LOCATION_GRAVE,1,nil) end
	-- 向自己发送选择除外卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让自己从对方墓地选择1张符合条件的魔法·陷阱卡作为效果对象。
	local g=Duel.SelectTarget(tp,c38412161.remfilter,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 登记当前连锁将要除外该对象卡片的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- e2的处理函数：若对象卡仍与效果关联则将其表侧除外。
function c38412161.remop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的除外对象卡片。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将该对象卡片表侧表示除外。【脚本缺陷/YGO402】效果e2的初始化缺少e2:SetCategory(CATEGORY_REMOVE)，虽然remtg已调用Duel.SetOperationInfo，但依赖e:GetCategory()/IsHasCategory的判定无法识别该效果含除外分类，应补上e2:SetCategory(CATEGORY_REMOVE)。
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
