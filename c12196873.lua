--メタファイズ・デコイドラゴン
-- 效果：
-- ←1 【灵摆】 1→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：自己怪兽被选择作为攻击对象时，从自己墓地的怪兽以及除外的自己怪兽之中以1只「玄化」怪兽为对象才能发动。这张卡除外，作为对象的怪兽攻击表示特殊召唤。
-- 【怪兽效果】
-- 这个卡名的①②的怪兽效果1回合各能使用1次。
-- ①：自己怪兽被选择作为攻击对象时，从自己墓地的怪兽以及除外的自己怪兽之中以1只「玄化」怪兽为对象才能发动。场上的这张卡除外，作为对象的怪兽攻击表示特殊召唤。
-- ②：这张卡被除外的下个回合的准备阶段才能发动。除外的这张卡特殊召唤。
function c12196873.initial_effect(c)
	-- 为灵摆怪兽添加灵摆属性（灵摆召唤与灵摆卡的发动）。
	aux.EnablePendulumAttribute(c)
	-- ①：自己怪兽被选择作为攻击对象时，从自己墓地的怪兽以及除外的自己怪兽之中以1只「玄化」怪兽为对象才能发动。这张卡除外，作为对象的怪兽攻击表示特殊召唤。（注：e1及克隆的e2的SetCategory漏写了CATEGORY_REMOVE，见第60行诊断）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(12196873,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_BE_BATTLE_TARGET)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,12196873)
	e1:SetCondition(c12196873.spcon1)
	e1:SetTarget(c12196873.sptg1)
	e1:SetOperation(c12196873.spop1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,12196874)
	c:RegisterEffect(e2)
	-- ②：这张卡被除外的下个回合的准备阶段才能发动。除外的这张卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(12196873,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetCountLimit(1,12196875)
	e3:SetRange(LOCATION_REMOVED)
	e3:SetCondition(c12196873.spcon2)
	e3:SetTarget(c12196873.sptg2)
	e3:SetOperation(c12196873.spop2)
	c:RegisterEffect(e3)
end
-- 灵摆①/怪兽①效果的发动条件：确认当前存在被攻击对象且其控制者是自己。
function c12196873.spcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 判断存在被攻击对象且该怪兽属于自己控制。
	return Duel.GetAttackTarget() and Duel.GetAttackTarget():IsControler(tp)
end
-- 特殊召唤对象过滤函数：筛选墓地或表侧除外状态的「玄化」怪兽，且能以表侧攻击表示特殊召唤。
function c12196873.spfilter(c,e,tp)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsSetCard(0x105) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
-- ①效果的对象校验与选择函数：检查自身可除外、除外自身后怪兽区有空位，且墓地或除外区存在合法对象。
function c12196873.sptg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and c12196873.spfilter(chkc,e,tp) end
	if chk==0 then return c:IsAbleToRemove()
		-- 检查将自身除外离场后，自己怪兽区是否仍有可用的空格。
		and Duel.GetMZoneCount(tp,c)>0
		-- 检查自己墓地与除外区中是否存在至少1只满足spfilter的「玄化」怪兽作为对象。
		and Duel.IsExistingTarget(c12196873.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向自己玩家发送提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在自己墓地与除外区中选择1只满足spfilter的「玄化」怪兽作为对象。
	local g=Duel.SelectTarget(tp,c12196873.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 设置操作信息：这张卡本身以CATEGORY_REMOVE除外。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,c,1,0,0)
	-- 设置操作信息：对象怪兽以CATEGORY_SPECIAL_SUMMON特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理函数：先将这张卡以效果表侧除外，确认进入除外区且对象仍关联后，将其表侧攻击表示特殊召唤。
function c12196873.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 【脚本缺陷/YGO402】此处作为效果处理调用Duel.Remove（且sptg已设置CATEGORY_REMOVE的OperationInfo），但e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_REMOVE（Clone出来的e2同样缺失）；应改为e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)，否则依赖e:IsHasCategory(CATEGORY_REMOVE)的效果或AI判定会漏检。
	if c:IsRelateToEffect(e) and Duel.Remove(c,POS_FACEUP,REASON_EFFECT)~=0
		and c:IsLocation(LOCATION_REMOVED) and tc:IsRelateToEffect(e) then
		-- 将对象「玄化」怪兽以表侧攻击表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK)
	end
end
-- 怪兽②效果的发动条件：确认当前回合数等于这张卡转移至除外区的回合数加1（即下个回合的准备阶段）。
function c12196873.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合数是否为这张卡被除外回合的下一回合。
	return Duel.GetTurnCount()==e:GetHandler():GetTurnID()+1
end
-- 怪兽②效果的发动检测与信息设置：检查自己怪兽区有空位且除外的这张卡自身可以特殊召唤。
function c12196873.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区是否存在至少1个可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：这张卡本身以CATEGORY_SPECIAL_SUMMON特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 怪兽②效果的处理函数：若这张卡仍与效果关联，则将其特殊召唤。
function c12196873.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将除外的这张卡表侧特殊召唤到自己场上。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
