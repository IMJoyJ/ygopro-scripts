--バニリン・エキストラクト
local s,id,o=GetID()
-- 注册这张卡的发动效果，以及①（场上存在2只以上非衍生物通常怪兽时抽卡数变为2）、②（卡从对方卡组送墓时特召通常怪兽）、③（高星低攻守通常怪兽特召或攻击宣言时炸对方场上1卡）四个效果。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 只要自己场上有衍生物以外的通常怪兽2只以上存在，自己在抽卡阶段的通常抽卡变成2张。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_DRAW_COUNT)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(1,0)
	e2:SetValue(2)
	e2:SetCondition(s.drcon)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。卡从对方的卡组被送去墓地的场合才能发动。从自己的手卡·卡组把1只通常怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	-- 这个卡名的③的效果1回合只能使用1次。5星以上且原本攻击力·原本守备力都在2000以下的通常怪兽特殊召唤的场合，或者那样的怪兽攻击宣言时，以对方场上1张卡为对象才能发动。那张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.descon)
	e4:SetTarget(s.destg)
	e4:SetOperation(s.desop)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EVENT_ATTACK_ANNOUNCE)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	c:RegisterEffect(e5)
end
-- 过滤函数：筛选场上表侧表示、非衍生物的通常怪兽。
function s.drfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_NORMAL) and not c:IsType(TYPE_TOKEN)
end
-- ①效果的适用条件函数：检查自己场上是否存在至少2只非衍生物的通常怪兽。
function s.drcon(e)
	-- 检查自己怪兽区是否存在至少2只满足s.drfilter条件的通常怪兽。
	return Duel.IsExistingMatchingCard(s.drfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,2,nil)
end
-- 过滤函数：判断卡片是否从对方卡组送去墓地。
function s.spfilter1(c,tp)
	return c:IsPreviousLocation(LOCATION_DECK) and c:GetPreviousControler()==1-tp
end
-- ②效果的发动条件函数：检查送去墓地的卡片组中是否有从对方卡组送墓的卡。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.spfilter1,1,nil,tp)
end
-- 过滤函数：筛选手卡或卡组中可特殊召唤的通常怪兽。
function s.spfilter2(c,e,tp)
	return c:IsType(TYPE_NORMAL) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标设定函数：检查自己怪兽区是否有空位，且手卡或卡组是否存在可特殊召唤的通常怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己怪兽区至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡或卡组是否存在至少1只满足s.spfilter2条件的通常怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置本次效果从自己手卡·卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- ②效果的处理函数：确认怪兽区有空位后，从自己手卡或卡组选择1只通常怪兽表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时检查自己怪兽区是否仍有可用空位。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向自己玩家发送「请选择要特殊召唤的卡」的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从自己手卡或卡组选择1只满足s.spfilter2条件的通常怪兽。
		local g=Duel.SelectMatchingCard(tp,s.spfilter2,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将选中的通常怪兽表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 过滤函数：筛选场上表侧表示、5星以上且原本攻击力和原本守备力均在2000以下的通常怪兽。
function s.desfilter(c)
	return c:IsType(TYPE_NORMAL) and c:IsLevelAbove(5) and c:GetBaseAttack()<=2000 and c:GetBaseDefense()<=2000
		and c:IsFaceup()
end
-- ③效果的发动条件函数：检查触发事件的卡片组中是否存在满足s.desfilter条件的通常怪兽。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.desfilter,1,nil)
end
-- ③效果的目标设定函数：检查并选择对方场上1张卡作为破坏对象。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 发动可行性检查：确认对方场上是否存在至少1张卡。
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向自己玩家发送「请选择要破坏的卡」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家选择对方场上1张卡作为取对象目标。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置破坏该对象卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ③效果的处理函数：确认对象卡仍与连锁相关且在场上后将其破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次效果选取的对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsOnField() then
		-- 以效果破坏选中的对象卡。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
