--アトランティスの暴翼
local s,id,o=GetID()
-- 初始化卡片，注册卡名记述列表、卡名变更效果以及手卡起动效果e1和墓地起动效果e2
function s.initial_effect(c)
	-- 声明这张卡的卡文本中记述了「海」与「龙都 亚特兰蒂斯」的卡名
	aux.AddCodeList(c,22702055,38391684)
	-- 注册永续效果，使这张卡在怪兽区域存在时卡名当作「海」使用
	aux.EnableChangeCode(c,22702055)
	-- 这个卡名的①②的效果1回合各能使用1次。①：把手卡的这张卡和手卡或自己场上表侧表示的1张魔法·陷阱卡或者「海」送去墓地，以对方场上1张卡为对象才能发动。那张卡送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.tgcost)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	-- ②：自己场上有「龙都 亚特兰蒂斯」存在的场合，把墓地的这张卡除外才能发动。从手卡·卡组把1只4星以下的海龙族怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	-- 设置将墓地的这张卡本身除外作为发动代价的通用代价函数
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 过滤可作为代价送去墓地的卡：位于手卡或场上表侧表示，且为魔法·陷阱卡或「海」
function s.cfilter(c)
	return c:IsFaceupEx() and (c:IsType(TYPE_SPELL+TYPE_TRAP) or c:IsCode(22702055)) and c:IsAbleToGraveAsCost()
end
-- 效果①的代价函数：将手卡的这张卡与另1张满足条件的卡一并送去墓地
function s.tgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查发动条件：自身可作为代价送墓，且手卡·场上除自身外存在至少1张满足cfilter条件的卡
	if chk==0 then return c:IsAbleToGraveAsCost() and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,c) end
	-- 发送选择提示，提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己手卡·场上除自身外选择1张满足条件的卡
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,c)
	g:AddCard(c)
	-- 将选择的卡与这张卡作为代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 效果①的对象选择函数：指定对方场上1张可送去墓地的卡为对象
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and chkc:IsAbleToGrave() end
	-- 检查对方场上是否存在可作为对象送去墓地的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToGrave,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 发送选择提示，提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从对方场上选择1张可送去墓地的卡作为对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToGrave,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置送去墓地效果的连锁操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
end
-- 效果①的处理函数：若对象仍在场上且与连锁保持联系，则将其送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果①选取的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsOnField() then
		-- 将对象卡以效果送去墓地
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
end
-- 过滤场上表侧表示的「龙都 亚特兰蒂斯」
function s.cfilter2(c)
	return c:IsFaceup() and c:IsCode(38391684)
end
-- 效果②的发动条件函数：检查自己场上或场地环境是否存在「龙都 亚特兰蒂斯」
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己场上是否有表侧表示的「龙都 亚特兰蒂斯」或场地环境视为「龙都 亚特兰蒂斯」
	return Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_ONFIELD,0,1,nil) or Duel.IsEnvironment(38391684,tp)
end
-- 过滤可特殊召唤的4星以下海龙族怪兽
function s.spfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsRace(RACE_SEASERPENT)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的目标函数：检查怪兽区空位以及手卡·卡组中是否存在可特殊召唤的4星以下海龙族怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组或手卡中是否存在可特殊召唤的4星以下海龙族怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置从卡组·手卡特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND)
end
-- 效果②的处理函数：从手卡·卡组选择1只4星以下的海龙族怪兽表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 再次检查自己怪兽区是否有空位，若无则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 发送选择提示，提示玩家选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从手卡·卡组中选择1只可特殊召唤的4星以下海龙族怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽在自己场上表侧表示特殊召唤
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
