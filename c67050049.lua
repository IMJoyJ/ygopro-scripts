--海晶乙女ウルピス
local s,id,o=GetID()
-- 初始化卡片效果，注册从手卡特殊召唤（e1）、召唤/特殊召唤成功盖放卡组魔陷（e2/e3）以及送墓抽卡（e4）的效果。
function s.initial_effect(c)
	-- ①：从手卡把这张卡以外的1张「海晶少女」卡或水属性怪兽丢弃才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤的场合才能发动。从卡组把1张「海晶少女」魔法·陷阱卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- ③：把自己场上1只表侧表示的「海晶少女」连接怪兽送去墓地才能发动。自己抽1张。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_DRAW)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCountLimit(1,id+o*2)
	e4:SetCost(s.drcost)
	e4:SetTarget(s.drtg)
	e4:SetOperation(s.drop)
	c:RegisterEffect(e4)
end
-- 过滤手卡中可作为代价丢弃的「海晶少女」卡或水属性怪兽。
function s.cfilter(c)
	return c:IsDiscardable() and (c:IsSetCard(0x12b) or (c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_WATER)))
end
-- 支付①效果的发动代价，检查并从手卡丢弃1张满足条件的卡。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认手卡中存在这张卡以外至少1张可丢弃的「海晶少女」卡或水属性怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 让玩家从手卡选择1张这张卡以外的符合条件的卡作为代价丢弃。
	Duel.DiscardHand(tp,s.cfilter,1,1,REASON_COST+REASON_DISCARD,e:GetHandler())
end
-- ①效果的对象与发动条件检查，确认自身可特殊召唤并登记特殊召唤的操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向引擎登记此效果将把自身特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数，确认自身仍在连锁关联中后将其表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将这张卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤卡组中可盖放的「海晶少女」魔法·陷阱卡。
function s.setfilter(c)
	return c:IsSetCard(0x12b) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
-- ②效果的发动条件检查，确认卡组中存在可盖放的「海晶少女」魔法·陷阱卡。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查卡组中是否存在至少1张可盖放的「海晶少女」魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- ②效果的处理函数，从卡组选择1张「海晶少女」魔法·陷阱卡盖放到自己场上。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送提示消息，引导玩家选择要盖放的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家从卡组选择1张符合条件的「海晶少女」魔法·陷阱卡。
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的魔法·陷阱卡盖放到自己场上。
		Duel.SSet(tp,g)
	end
end
-- 过滤自己场上表侧表示且可作为代价送去墓地的「海晶少女」连接怪兽。
function s.drfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x12b) and c:IsAllCardTypes(TYPE_LINK+TYPE_MONSTER) and c:IsAbleToGraveAsCost()
end
-- 支付③效果的发动代价，检查并把场上1只符合条件的「海晶少女」连接怪兽送去墓地。
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己场上存在至少1只表侧表示且可送去墓地的「海晶少女」连接怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.drfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 发送提示消息，引导玩家选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己场上选择1只符合条件的「海晶少女」连接怪兽。
	local g=Duel.SelectMatchingCard(tp,s.drfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 将选中的「海晶少女」连接怪兽作为代价送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ③效果的对象检查与信息设置，确认玩家可以抽1张卡并指定对象玩家与抽卡数量。
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否可以进行抽1张卡的效果处理。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为自己。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为1。
	Duel.SetTargetParam(1)
	-- 向引擎登记自己将抽1张卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ③效果的处理函数，获取对象玩家与抽卡数量后执行抽卡。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁预设的对象玩家和抽卡数量参数。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让对象玩家以效果原因抽取1张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
