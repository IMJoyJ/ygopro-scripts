--Kerolia the Frolicsome
local s,id,o=GetID()
-- 初始化卡片效果，注册手卡·墓地特召的①效果和场上盖放除外区通常陷阱的②效果
function s.initial_effect(c)
	-- ①：这张卡在手卡·墓地存在，场上的魔法·陷阱卡回到手卡的场合才能发动。这张卡守备表示特殊召唤。从墓地特殊召唤的这张卡从场上离开的场合除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_TO_HAND)
	e1:SetRange(LOCATION_GRAVE+LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon1)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡在怪兽区域存在，这张卡以外的场上的卡回到手卡的场合，以自己除外状态的1张通常陷阱卡为对象才能发动。那张卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_TO_HAND)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.setcon)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
-- ①效果触发条件过滤函数，检查回到手卡的卡之前是否在场上且原先为魔法或陷阱卡
function s.cfilter1(c,tp)
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:GetPreviousTypeOnField()&(TYPE_SPELL+TYPE_TRAP)~=0
end
-- ①效果发动条件函数，判断本次加入手卡事件中是否存在原先在场上的魔法·陷阱卡
function s.spcon1(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter1,1,nil,tp)
end
-- ①效果目标与空位检查函数，确认自己怪兽区有空位且这张卡能守备表示特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区域是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_DEFENSE) end
	-- 登记将这张卡自身特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理函数，将手卡·墓地的这张卡守备表示特召，若从墓地特召则附加离场除外效果
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡仍与当前连锁相关且未受王家长眠之谷效果限制
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c)
		-- 以表侧或里侧守备表示将这张卡特殊召唤到自己场上并确认召唤成功
		and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_DEFENSE)>0 then
		if c:IsPosition(POS_FACEDOWN_DEFENSE) then
			-- 若以里侧守备表示特殊召唤，则将这张卡给对方确认
			Duel.ConfirmCards(1-tp,c)
		end
		if c:IsSummonLocation(LOCATION_GRAVE) then
			-- 从墓地特殊召唤的这张卡从场上离开的场合除外。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e1:SetValue(LOCATION_REMOVED)
			e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
			c:RegisterEffect(e1,true)
		end
	end
end
-- ②效果触发条件过滤函数，检查回到手卡的卡之前是否在场上
function s.cfilter2(c,tp)
	return c:IsPreviousLocation(LOCATION_ONFIELD)
end
-- ②效果发动条件函数，判断本次回到手卡的卡中是否存在除这张卡自身以外的场上的卡
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter2,1,e:GetHandler(),tp)
end
-- ②效果对象过滤函数，筛选表侧表示、属于通常陷阱卡且能够盖放的卡
function s.setfilter(c)
	return c:IsFaceup() and c:GetType()==TYPE_TRAP and c:IsSSetable()
end
-- ②效果取对象函数，检查并选择自己除外状态的1张通常陷阱卡作为对象
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and s.setfilter(chkc) end
	-- 检查自己除外区是否存在至少1张满足条件的通常陷阱卡作为对象
	if chk==0 then return Duel.IsExistingTarget(s.setfilter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 提示玩家tp选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 从自己除外状态选择1张通常陷阱卡作为效果对象
	Duel.SelectTarget(tp,s.setfilter,tp,LOCATION_REMOVED,0,1,1,nil)
end
-- ②效果处理函数，若对象卡仍与当前连锁相关，将其盖放到自己场上
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前效果指定的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() then
		-- 将对象通常陷阱卡盖放到自己魔法与陷阱区域
		Duel.SSet(tp,tc)
	end
end
