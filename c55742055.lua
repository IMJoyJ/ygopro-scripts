--円卓の聖騎士
-- 效果：
-- ①：自己结束阶段，自己的场上·墓地的「圣骑士」卡种类的以下效果各能发动1次。
-- ●3种类以上：从卡组把1张「圣骑士」卡送去墓地。
-- ●6种类以上：从手卡把1只「圣骑士」怪兽特殊召唤。那之后，可以从手卡把1张「圣剑」装备魔法卡给那只怪兽装备。
-- ●9种类以上：以自己墓地1只「圣骑士」怪兽为对象才能发动。那只怪兽加入手卡。
-- ●12种类：自己从卡组抽1张。
function c55742055.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己结束阶段，自己的场上·墓地的「圣骑士」卡种类的以下效果各能发动1次。●3种类以上：从卡组把1张「圣骑士」卡送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(55742055,0))  --"从卡组把1张「圣骑士」卡送去墓地"
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetLabel(3)
	e2:SetCountLimit(1)
	e2:SetCondition(c55742055.effcon)
	e2:SetTarget(c55742055.target1)
	e2:SetOperation(c55742055.operation1)
	c:RegisterEffect(e2)
	-- ●6种类以上：从手卡把1只「圣骑士」怪兽特殊召唤。那之后，可以从手卡把1张「圣剑」装备魔法卡给那只怪兽装备。（注意：eqfilter漏写not c:IsForbidden()校验，详见第105行）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(55742055,1))  --"从手卡把1只「圣骑士」怪兽特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetLabel(6)
	e3:SetCountLimit(1)
	e3:SetCondition(c55742055.effcon)
	e3:SetTarget(c55742055.target2)
	e3:SetOperation(c55742055.operation2)
	c:RegisterEffect(e3)
	-- ●9种类以上：以自己墓地1只「圣骑士」怪兽为对象才能发动。那只怪兽加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(55742055,2))  --"选择自己墓地1只「圣骑士」怪兽加入手卡"
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e4:SetRange(LOCATION_FZONE)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetLabel(9)
	e4:SetCountLimit(1)
	e4:SetCondition(c55742055.effcon)
	e4:SetTarget(c55742055.target3)
	e4:SetOperation(c55742055.operation3)
	c:RegisterEffect(e4)
	-- ●12种类：自己从卡组抽1张。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(55742055,3))  --"抽1张卡"
	e5:SetCategory(CATEGORY_DRAW)
	e5:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e5:SetRange(LOCATION_FZONE)
	e5:SetCode(EVENT_PHASE+PHASE_END)
	e5:SetCountLimit(1)
	e5:SetCondition(c55742055.condition4)
	e5:SetTarget(c55742055.target4)
	e5:SetOperation(c55742055.operation4)
	c:RegisterEffect(e5)
end
-- 种类统计过滤函数：判断卡是否为表侧表示或位于墓地，且带有「圣骑士」（0x107a）字段
function c55742055.confilter(c)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsSetCard(0x107a)
end
-- 共用发动条件函数：在自己结束阶段统计自己场上表侧与墓地中不同卡名的「圣骑士」卡种类数是否达到e:GetLabel()
function c55742055.effcon(e,tp,eg,ep,ev,re,r,rp)
	-- 若当前不是自己的回合则返回false
	if Duel.GetTurnPlayer()~=tp then return false end
	-- 获取自己墓地和场上满足confilter条件的「圣骑士」卡组
	local g=Duel.GetMatchingGroup(c55742055.confilter,tp,LOCATION_GRAVE+LOCATION_ONFIELD,0,nil)
	return g:GetClassCount(Card.GetCode)>=e:GetLabel()
end
-- 3种类效果过滤函数：判断卡是否带有「圣骑士」（0x107a）字段且可送去墓地
function c55742055.filter1(c)
	return c:IsSetCard(0x107a) and c:IsAbleToGrave()
end
-- 3种类效果目标检查：检查自己卡组是否存在可送去墓地的「圣骑士」卡并登记操作信息
function c55742055.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在满足filter1条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c55742055.filter1,tp,LOCATION_DECK,0,1,nil) end
	-- 登记送去墓地操作信息：预计从自己卡组把1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- 3种类效果处理函数：从卡组选1张「圣骑士」卡送去墓地
function c55742055.operation1(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己提示选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己卡组选择1张满足filter1条件的「圣骑士」卡
	local g=Duel.SelectMatchingCard(tp,c55742055.filter1,tp,LOCATION_DECK,0,1,1,nil)
	-- 将选择的卡以效果送去墓地
	Duel.SendtoGrave(g,REASON_EFFECT)
end
-- 6种类效果过滤函数：判断卡是否为「圣骑士」（0x107a）字段且可特殊召唤
function c55742055.filter2(c,e,tp)
	return c:IsSetCard(0x107a) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 6种类效果目标检查：检查自己怪兽区是否有空位且手卡存在可特殊召唤的「圣骑士」怪兽
function c55742055.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区可用格数是否大于0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡是否存在满足filter2条件的「圣骑士」怪兽
		and Duel.IsExistingMatchingCard(c55742055.filter2,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记特殊召唤操作信息：预计从自己手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 装备过滤函数：检查卡是否为「圣剑」（0x207a）装备魔法、满足装备对象及唯一性限制（缺陷：漏写and not c:IsForbidden()，详见第105行）
function c55742055.eqfilter(c,tc,tp)
	return c:IsType(TYPE_EQUIP) and c:IsSetCard(0x207a) and c:CheckEquipTarget(tc) and c:CheckUniqueOnField(tp)
end
-- 6种类效果处理函数：从手卡特殊召唤1只「圣骑士」怪兽，之后可选从手卡装备1张「圣剑」装备魔法（存在禁止令未校验缺陷，详见第105行）
function c55742055.operation2(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区无空位则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己提示选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡选择1只满足filter2条件的「圣骑士」怪兽
	local g=Duel.SelectMatchingCard(tp,c55742055.filter2,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 若未选到怪兽或特殊召唤失败则返回，不执行后续装备
	if not tc or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	-- 获取手卡中满足eqfilter条件、可装备给tc的「圣剑」装备魔法卡组
	local tg=Duel.GetMatchingGroup(c55742055.eqfilter,tp,LOCATION_HAND,0,nil,tc,tp)
	-- 若有可装备的「圣剑」、自己魔陷区有空位且玩家选择「是」，则执行装备处理
	if tg:GetCount()>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(55742055,4)) then  --"是否把装备魔法卡给那只怪兽装备？"
		-- 中断当前效果，使特殊召唤与装备视为不同时处理
		Duel.BreakEffect()
		-- 向自己提示选择要装备的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		local sg=tg:Select(tp,1,1,nil)
		-- 【真缺陷 / YGO382】将手卡选出的「圣剑」装备魔法经Duel.Equip置入场上装备给tc，但eqfilter缺少not c:IsForbidden()校验；ocgcore的field::equip与card_check_equip_target均不检查STATUS_FORBIDDEN，违背禁止令裁定（fid=14185/14310），被禁止宣言的「圣剑」仍可能被误装备。应在eqfilter补上and not c:IsForbidden()
		Duel.Equip(tp,sg:GetFirst(),tc)
	end
end
-- 9种类效果过滤函数：判断卡是否为「圣骑士」（0x107a）怪兽且可加入手卡
function c55742055.thfilter(c)
	return c:IsSetCard(0x107a) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 9种类效果目标检查：以自己墓地1只可加入手卡的「圣骑士」怪兽为对象并登记操作信息
function c55742055.target3(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c55742055.thfilter(chkc) end
	-- 检查自己墓地是否存在满足thfilter条件的可选对象怪兽
	if chk==0 then return Duel.IsExistingTarget(c55742055.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己提示选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1只「圣骑士」怪兽作为取对象目标
	local g=Duel.SelectTarget(tp,c55742055.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记加入手卡操作信息：预计将所选的1只对象怪兽加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 9种类效果处理函数：若对象怪兽仍与本效果有关联，则将其加入手卡
function c55742055.operation3(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以效果加入自己手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- 12种类效果发动条件：在自己结束阶段判断自己场上表侧与墓地的「圣骑士」卡是否恰好有12种类
function c55742055.condition4(e,tp,eg,ep,ev,re,r,rp)
	-- 若当前不是自己的回合则返回false
	if Duel.GetTurnPlayer()~=tp then return false end
	-- 获取自己墓地和场上满足confilter条件的「圣骑士」卡组
	local g=Duel.GetMatchingGroup(c55742055.confilter,tp,LOCATION_GRAVE+LOCATION_ONFIELD,0,nil)
	return g:GetClassCount(Card.GetCode)==12
end
-- 12种类效果目标检查：检查自己能否抽1张卡并登记操作信息
function c55742055.target4(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否可以因效果从卡组抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 登记抽卡操作信息：预计自己抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 12种类效果处理函数：自己从卡组抽1张卡
function c55742055.operation4(e,tp,eg,ep,ev,re,r,rp)
	-- 让玩家tp以效果从卡组抽1张卡
	Duel.Draw(tp,1,REASON_EFFECT)
end
