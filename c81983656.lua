--BF T－漆黒のホーク・ジョー
-- 效果：
-- 「黑羽」调整＋调整以外的「黑羽」怪兽1只以上
-- 「黑羽驯鸟师-漆黑之鹰匠·乔」的①②的效果1回合各能使用1次。
-- ①：以自己墓地1只5星以上的鸟兽族怪兽为对象才能发动。那只怪兽特殊召唤。
-- ②：这张卡成为对方的效果的对象时或者成为对方怪兽的攻击对象时，以这张卡以外的自己场上1只「黑羽」怪兽为对象才能发动。那个对象转移为作为正确对象的那只怪兽。
function c81983656.initial_effect(c)
	-- 同调召唤手续：「黑羽」调整＋调整以外的「黑羽」（0x33）怪兽1只以上
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x33),aux.NonTuner(Card.IsSetCard,0x33),1)
	c:EnableReviveLimit()
	-- 「黑羽驯鸟师-漆黑之鹰匠·乔」的①的效果1回合只能使用1次。①：以自己墓地1只5星以上的鸟兽族怪兽为对象才能发动。那只怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(81983656,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,81983656)
	e1:SetTarget(c81983656.sptg)
	e1:SetOperation(c81983656.spop)
	c:RegisterEffect(e1)
	-- 「黑羽驯鸟师-漆黑之鹰匠·乔」的②的效果1回合只能使用1次（与e3共用81983657次数）。②：这张卡成为对方怪兽的攻击对象时，以这张卡以外的自己场上1只「黑羽」怪兽为对象才能发动。那个对象转移为作为正确对象的那只怪兽。（注意：cbtg第66行的if chkc then同样漏写了chkc~=e:GetHandler()自身排除校验）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_BE_BATTLE_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,81983657)
	e2:SetCondition(c81983656.cbcon)
	e2:SetTarget(c81983656.cbtg)
	e2:SetOperation(c81983656.cbop)
	c:RegisterEffect(e2)
	-- 「黑羽驯鸟师-漆黑之鹰匠·乔」的②的效果1回合只能使用1次（与e2共用81983657次数）。②：这张卡成为对方的效果的对象时，以这张卡以外的自己场上1只「黑羽」怪兽为对象才能发动。那个对象转移为作为正确对象的那只怪兽。（注意：cetg第86行存在真实的YGO304缺陷，详见第86行说明）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,81983657)
	e3:SetCondition(c81983656.cecon)
	e3:SetTarget(c81983656.cetg)
	e3:SetOperation(c81983656.ceop)
	c:RegisterEffect(e3)
end
-- ①效果的特召过滤器：筛选等级5以上、鸟兽族且可正常特殊召唤的怪兽
function c81983656.spfilter(c,e,tp)
	return c:IsLevelAbove(5) and c:IsRace(RACE_WINDBEAST) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的目标函数：校验转移对象，检查自己怪兽区有空位且墓地有满足条件的怪兽，选择1只为对象并登记特召信息
function c81983656.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c81983656.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只满足s.spfilter的怪兽
		and Duel.IsExistingTarget(c81983656.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示自己选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 选择自己墓地1只满足s.spfilter的怪兽设为对象
	local g=Duel.SelectTarget(tp,c81983656.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记特殊召唤该对象怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理函数：对象怪兽仍与本效果相关联时将其表侧表示特殊召唤到自己场上
function c81983656.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②（转移攻击对象）的条件函数：非代替原因触发且当前攻击对象正是本卡
function c81983656.cbcon(e,tp,eg,ep,ev,re,r,rp)
	-- 排除REASON_REPLACE代替情形，并确认被攻击对象为本卡（e:GetHandler()）
	return r~=REASON_REPLACE and Duel.GetAttackTarget()==e:GetHandler()
end
-- ②（转移攻击对象）的目标过滤器：筛选自己场上表侧表示的「黑羽」（0x33）怪兽，且属于对方攻击怪兽的可攻击对象集合at
function c81983656.cbfilter(c,at)
	return c:IsFaceup() and c:IsSetCard(0x33) and at:IsContains(c)
end
-- ②（转移攻击对象）的目标函数：获取可攻击对象集合，选择本卡以外的1只满足条件的「黑羽」怪兽为对象。【同类缺陷 YGO304】：第66行if chkc then分支同样漏写了chkc~=e:GetHandler()自身排除校验，与同函数IsExistingTarget/SelectTarget排除e:GetHandler()不一致，可能被暗迁士等转移对象效果非法转回本卡自身，正确写法应补充and chkc~=e:GetHandler()
function c81983656.cbtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取当前攻击怪兽的可攻击对象卡片组at
	local at=Duel.GetAttacker():GetAttackableTarget()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c81983656.cbfilter(chkc,at) end
	-- 检查自己场上除本卡外是否存在满足cbfilter条件的「黑羽」怪兽
	if chk==0 then return Duel.IsExistingTarget(c81983656.cbfilter,tp,LOCATION_MZONE,0,1,e:GetHandler(),at) end
	-- 提示自己选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 选择自己场上除本卡外的1只满足cbfilter条件的「黑羽」怪兽设为对象
	Duel.SelectTarget(tp,c81983656.cbfilter,tp,LOCATION_MZONE,0,1,1,e:GetHandler(),at)
end
-- ②（转移攻击对象）的处理函数：若对象仍与本效果关联且攻击怪兽不免疫本效果，则将攻击对象转移为该怪兽
function c81983656.cbop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽仍与本效果关联且对方攻击怪兽不受本效果免疫影响
	if tc:IsRelateToEffect(e) and not Duel.GetAttacker():IsImmuneToEffect(e) then
		-- 将本次攻击的攻击对象转移为对象怪兽tc
		Duel.ChangeAttackTarget(tc)
	end
end
-- ②（转移效果对象）的条件函数：非自身发动、由对方发动、具有取对象属性，且唯一对象正是本卡
function c81983656.cecon(e,tp,eg,ep,ev,re,r,rp)
	if e==re or rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取当前连锁ev的对象卡片组
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return g and g:GetCount()==1 and g:GetFirst()==e:GetHandler()
end
-- ②（转移效果对象）的目标过滤器：筛选表侧表示的「黑羽」（0x33）怪兽且对连锁ev而言是合法对象
function c81983656.cefilter(c,ct)
	-- 检查是否为表侧表示「黑羽」怪兽并调用Duel.CheckChainTarget校验其是否为连锁ct的正确对象
	return c:IsFaceup() and c:IsSetCard(0x33) and Duel.CheckChainTarget(ct,c)
end
-- ②（转移效果对象）的目标函数：校验转移对象并选择本卡以外的1只满足cefilter条件的「黑羽」怪兽为对象（第86行存在真实的YGO304缺陷，详见第86行说明）
function c81983656.cetg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 YGO304】：if chkc then对象转移校验缺少自身排除（chkc~=e:GetHandler()），与同函数Duel.IsExistingTarget/Duel.SelectTarget排除e:GetHandler()及卡文「以这张卡以外的…」不一致。实际影响：本卡自身是表侧「黑羽」怪兽且已是ev的合法对象，当对方连锁暗迁士等转移对象效果时，引擎会误判本卡自身也是e3的合法转移目标，从而可能将对象转移回本卡自身。正确写法应改为if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc~=e:GetHandler() and c81983656.cefilter(chkc,ev) end
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c81983656.cefilter(chkc,ev) end
	-- 检查自己场上除本卡外是否存在满足cefilter条件的「黑羽」怪兽
	if chk==0 then return Duel.IsExistingTarget(c81983656.cefilter,tp,LOCATION_MZONE,0,1,e:GetHandler(),ev) end
	-- 提示自己选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 选择自己场上除本卡外的1只满足cefilter条件的「黑羽」怪兽设为对象
	Duel.SelectTarget(tp,c81983656.cefilter,tp,LOCATION_MZONE,0,1,1,e:GetHandler(),ev)
end
-- ②（转移效果对象）的处理函数：若对象仍与本效果关联，则将连锁ev的效果对象转移为该怪兽
function c81983656.ceop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将连锁ev的效果对象替换为仅包含tc的卡片组
		Duel.ChangeTargetCard(ev,Group.FromCards(tc))
	end
end
