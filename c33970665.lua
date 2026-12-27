--ポンコツの意地
-- 效果：
-- 选择在自己墓地存在的3只名字带有「废铁」的怪兽发动。对方选择那些中的1只。那只怪兽在自己或对方场上特殊召唤，其余的卡从游戏中除外。
function c33970665.initial_effect(c)
	-- 选择在自己墓地存在的3只名字带有「废铁」的怪兽发动。对方选择那些中的1只。那只怪兽在自己或对方场上特殊召唤，其余的卡从游戏中除外。【脚本缺陷 YGO402】e1的SetCategory仅写了CATEGORY_SPECIAL_SUMMON，遗漏了CATEGORY_REMOVE，且target也未登记CATEGORY_REMOVE操作信息；会影响依赖HasCategory(CATEGORY_REMOVE)的效果判定或AI识别，应补全为CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c33970665.target)
	e1:SetOperation(c33970665.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数filter：判断卡片是否为名字带有「废铁」(0x24)的怪兽，且能被特殊召唤到自己或对方场上。
function c33970665.filter(c,e,tp)
	return c:IsSetCard(0x24) and (c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		or c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp))
end
-- 发动时的目标函数target：检查自己或对方怪兽区至少有1个空位，且自己墓地有3只以上符合filter条件的「废铁」怪兽。
function c33970665.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c33970665.filter(chkc,e,tp) end
	-- 发动检查：确认自己或对方的主要怪兽区至少有1个空位。
	if chk==0 then return (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0)
		-- 发动检查：确认自己墓地存在至少3只满足filter条件的「废铁」怪兽可作为对象。
		and Duel.IsExistingTarget(c33970665.filter,tp,LOCATION_GRAVE,0,3,nil,e,tp) end
	-- 向自己发送选择提示信息：“请选择3只名字带有「废铁」的怪兽”。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(33970665,2))  --"请选择3只名字带有「废铁」的怪兽"
	-- 让自己在墓地中选择3只「废铁」怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c33970665.filter,tp,LOCATION_GRAVE,0,3,3,nil,e,tp)
	-- 登记操作信息：预计从对象卡中特殊召唤1只怪兽（另注：此处未同时登记其余对象卡的CATEGORY_REMOVE操作信息）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果处理函数activate：过滤仍关联的对象卡，确认有空位后由对方挑选1只怪兽，再根据双方空位和可特召条件由自己选择将其特召到哪一方场上。
function c33970665.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的对象卡并筛除不再与该效果保持关联的卡。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 获取自己主要怪兽区的可用空位数。
	local ft1=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 获取对方主要怪兽区的可用空位数。
	local ft2=Duel.GetLocationCount(1-tp,LOCATION_MZONE)
	if g:GetCount()==0 or (ft1==0 and ft2==0) then return end
	-- 向对方发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local tc=g:Select(1-tp,1,1,nil):GetFirst()
	local s1=ft1>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local s2=ft2>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp)
	local op=0
	-- 若双方场上都能特殊召唤该怪兽，则让自己在“在自己场上特殊召唤”与“在对方场上特殊召唤”间选择。
	if s1 and s2 then op=Duel.SelectOption(tp,aux.Stringid(33970665,0),aux.Stringid(33970665,1))  --"在自己场上特殊召唤/在对方场上特殊召唤"
	-- 若仅自己场上能特殊召唤该怪兽，则只能选择“在自己场上特殊召唤”(op=0)。
	elseif s1 then op=Duel.SelectOption(tp,aux.Stringid(33970665,0))  --"在自己场上特殊召唤"
	-- 若仅对方场上能特殊召唤该怪兽，则只能选择“在对方场上特殊召唤”(op=1)。
	elseif s2 then op=Duel.SelectOption(tp,aux.Stringid(33970665,1))+1  --"在对方场上特殊召唤"
	else op=2 end
	-- 若选择了选项0，则将该怪兽表侧表示特殊召唤到自己场上。
	if op==0 then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	-- 若选择了选项1，则将该怪兽表侧表示特殊召唤到对方场上。
	elseif op==1 then Duel.SpecialSummon(tc,0,tp,1-tp,false,false,POS_FACEUP) end
	g:RemoveCard(tc)
	-- 将未被选中的其余对象卡以表侧表示从游戏中除外。【脚本缺陷 YGO402】此处调用了Duel.Remove(g,POS_FACEUP,REASON_EFFECT)，但效果e1注册时SetCategory只设置了CATEGORY_SPECIAL_SUMMON，遗漏了CATEGORY_REMOVE，导致依赖HasCategory(CATEGORY_REMOVE)的效果判定或AI识别漏检该卡包含除外处理，应补全为CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE。
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
