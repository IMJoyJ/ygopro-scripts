--ダイスロール・バトル
-- 效果：
-- ①：对方怪兽的攻击宣言时以自己墓地1只「疾行机人」怪兽为对象才能发动。那只怪兽和手卡1只「疾行机人」调整除外，把持有和那2只的原本等级合计相同等级的1只同调怪兽从额外卡组特殊召唤。
-- ②：对方战斗步骤把墓地的这张卡除外，以自己以及对方场上的表侧攻击表示的同调怪兽各1只为对象才能发动。那只对方的表侧攻击表示怪兽向那只自己怪兽作出攻击，进行伤害计算。
function c88482761.initial_effect(c)
	-- ①：对方怪兽的攻击宣言时以自己墓地1只「疾行机人」怪兽为对象才能发动。那只怪兽和手卡1只「疾行机人」调整除外，把持有和那2只的原本等级合计相同等级的1只同调怪兽从额外卡组特殊召唤。（【脚本缺陷 YGO402】e1 的 SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，漏掉了 CATEGORY_REMOVE，应改为 e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(c88482761.condition)
	e1:SetTarget(c88482761.target)
	e1:SetOperation(c88482761.operation)
	c:RegisterEffect(e1)
	-- ②：对方战斗步骤把墓地的这张卡除外，以自己以及对方场上的表侧攻击表示的同调怪兽各1只为对象才能发动。那只对方的表侧攻击表示怪兽向那只自己怪兽作出攻击，进行伤害计算。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(88482761,0))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCondition(c88482761.atkcon)
	-- 设置发动代价：将墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c88482761.atktg)
	e2:SetOperation(c88482761.atkop)
	c:RegisterEffect(e2)
end
-- 效果①的发动条件函数：仅在对方回合才能发动
function c88482761.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为对方（不等于控制者tp）
	return Duel.GetTurnPlayer()~=tp
end
-- 墓地目标过滤函数：筛选可除外的「疾行机人」怪兽，且手卡存在可配合其原本等级进行除外的「疾行机人」调整
function c88482761.rmfilter1(c,e,tp)
	return c:IsSetCard(0x2016) and c:IsAbleToRemove()
		-- 检查手卡是否存在至少1只满足 rmfilter2 条件的「疾行机人」调整怪兽
		and Duel.IsExistingMatchingCard(c88482761.rmfilter2,tp,LOCATION_HAND,0,1,nil,e,tp,c:GetOriginalLevel())
end
-- 手卡过滤函数：筛选可除外的「疾行机人」调整怪兽，且额外卡组存在等级等于两者原本等级之和的同调怪兽
function c88482761.rmfilter2(c,e,tp,lv)
	return c:IsSetCard(0x2016) and c:IsType(TYPE_TUNER) and c:IsAbleToRemove()
		-- 检查额外卡组是否存在至少1只等级等于两只素材原本等级合计且可特殊召唤的同调怪兽
		and Duel.IsExistingMatchingCard(c88482761.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c:GetOriginalLevel()+lv)
end
-- 额外卡组过滤函数：筛选等级等于合计值、可正常特殊召唤且额外卡组召唤格子足够的同调怪兽
function c88482761.spfilter(c,e,tp,lv)
	-- 判定卡片等级匹配、为同调怪兽、可被该效果特殊召唤，且自己场上存在可供从额外卡组特殊召唤的空位
	return c:IsLevel(lv) and c:IsType(TYPE_SYNCHRO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 效果①的目标函数：取自己墓地1只符合条件的「疾行机人」怪兽为对象，并登记除外与特殊召唤的操作信息
function c88482761.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c88482761.rmfilter1(chkc,e,tp) end
	-- 检查自己墓地是否存在可作为对象的「疾行机人」怪兽
	if chk==0 then return Duel.IsExistingTarget(c88482761.rmfilter1,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向玩家显示选择提示：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择1只符合条件的「疾行机人」怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c88482761.rmfilter1,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记操作信息：即将从自己墓地除外1张已选中的对象卡（注：未包含手卡将要被除外的第2张卡）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,tp,LOCATION_GRAVE)
	-- 登记操作信息：即将从额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果①的处理函数：确认墓地对象有效后，从手卡选1只「疾行机人」调整与之一并除外，若成功除外2张，则从额外卡组特殊召唤等级等于两者原本等级之和的1只同调怪兽
function c88482761.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local lv=tc:GetOriginalLevel()
	-- 向玩家显示选择提示：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从手卡选择1只可与对象怪兽等级合计对应额外卡组同调怪兽的「疾行机人」调整
	local g=Duel.SelectMatchingCard(tp,c88482761.rmfilter2,tp,LOCATION_HAND,0,1,1,nil,e,tp,lv)
	if g:GetCount()>0 then
		lv=lv+g:GetFirst():GetOriginalLevel()
		g:AddCard(tc)
		-- 【真实缺陷 / YGO402】此处调用 Duel.Remove(g,POS_FACEUP,REASON_EFFECT) 以效果方式除外2张卡，且 target 中也调用了 Duel.SetOperationInfo(0,CATEGORY_REMOVE,...)，但第7行 e1:SetCategory(CATEGORY_SPECIAL_SUMMON) 漏写了 CATEGORY_REMOVE。影响：依赖 e:IsHasCategory(CATEGORY_REMOVE) 判定除外效果的卡片效果或AI脚本将无法识别 e1 含除外操作。正确写法：第7行改为 e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)。
		if Duel.Remove(g,POS_FACEUP,REASON_EFFECT)==2 then
			-- 向玩家显示选择提示：请选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 让玩家从额外卡组选择1只等级等于被除外2只怪兽原本等级合计的同调怪兽
			local sg=Duel.SelectMatchingCard(tp,c88482761.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,lv)
			-- 将选中的同调怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 效果②的发动条件函数：仅在对方回合的战斗步骤才能发动
function c88482761.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否为对方回合且处于战斗步骤（PHASE_BATTLE_STEP）
	return Duel.GetTurnPlayer()~=tp and Duel.GetCurrentPhase()==PHASE_BATTLE_STEP
end
-- 过滤函数：筛选表侧攻击表示的同调怪兽
function c88482761.atkfilter(c)
	return c:IsType(TYPE_SYNCHRO) and c:IsPosition(POS_FACEUP_ATTACK)
end
-- 效果②的目标函数：校验自己与对方场上是否各存在至少1只表侧攻击表示的同调怪兽
function c88482761.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查自己怪兽区是否存在至少1只表侧攻击表示的同调怪兽
	if chk==0 then return Duel.IsExistingTarget(c88482761.atkfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 且检查对方怪兽区是否存在至少1只表侧攻击表示的同调怪兽
		and Duel.IsExistingTarget(c88482761.atkfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向玩家显示选择提示：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家选择自己场上1只表侧攻击表示的同调怪兽作为对象
	Duel.SelectTarget(tp,c88482761.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 向玩家显示选择提示：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家选择对方场上1只表侧攻击表示的同调怪兽作为对象，并暂存为攻击方
	local g2=Duel.SelectTarget(tp,c88482761.atkfilter,tp,0,LOCATION_MZONE,1,1,nil)
	e:SetLabelObject(g2:GetFirst())
end
-- 效果②的处理函数：若2只对象怪兽仍有效，且对方怪兽仍处于对方控制下的表侧攻击表示且不受免疫、自己怪兽仍在自己控制下，则令对方怪兽向自己怪兽发起攻击并执行伤害计算
function c88482761.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁全部对象卡并过滤出仍与效果e保持联系的卡片
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if g:GetCount()==2 then
		local c1=g:GetFirst()
		local c2=g:GetNext()
		if c1~=e:GetLabelObject() then c1,c2=c2,c1 end
		if c1:IsControler(1-tp) and c1:IsPosition(POS_FACEUP_ATTACK) and not c1:IsImmuneToEffect(e)
			and c2:IsControler(tp) then
			-- 令对方怪兽c1向自己怪兽c2进行伤害计算（第三个参数true表示视为新攻击宣言）
			Duel.CalculateDamage(c1,c2,true)
		end
	end
end
