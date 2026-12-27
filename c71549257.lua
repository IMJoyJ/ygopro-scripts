--H・C ナックル・ナイフ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上有1星怪兽以外的「英豪」怪兽存在的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡召唤·特殊召唤成功的场合，以自己场上1只战士族怪兽为对象才能发动。那只怪兽和这张卡的等级变成和那之内的1只的等级相同。这个效果的发动后，直到回合结束时自己不用超量怪兽不能攻击宣言。
local s,id,o=GetID()
-- 初始化卡片效果：注册①手卡特殊召唤起动效果，以及②③召唤·特殊召唤成功时的等级调整诱发效果
function c71549257.initial_effect(c)
	-- ①：自己场上有1星怪兽以外的「英豪」怪兽存在的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(71549257,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,71549257)
	e1:SetCondition(c71549257.spcon)
	e1:SetTarget(c71549257.sptg)
	e1:SetOperation(c71549257.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤成功的场合，以自己场上1只战士族怪兽为对象才能发动。那只怪兽和这张卡的等级变成和那之内的1只的等级相同。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(71549257,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,71549257+o)
	e2:SetTarget(c71549257.lvtg)
	e2:SetOperation(c71549257.lvop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- ①效果条件过滤：表侧表示、非1星的「英豪」（0x6f）怪兽
function c71549257.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x6f) and not c:IsLevel(1)
end
-- ①效果发动条件：检查自己怪兽区是否存在1星以外的「英豪」怪兽
function c71549257.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否至少有1只符合c71549257.filter条件的怪兽
	return Duel.IsExistingMatchingCard(c71549257.filter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果的target函数：检查自己主要怪兽区是否有空位且自身可以从手卡特殊召唤
function c71549257.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己主要怪兽区至少有1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果操作：确认自身仍与效果保持联系后从手卡表侧表示特殊召唤
function c71549257.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡从手卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②③效果对象过滤：表侧表示、有等级（1星以上）且等级与自身lv不同的战士族怪兽
function c71549257.lvfilter(c,lv)
	return c:IsFaceup() and c:IsRace(RACE_WARRIOR) and c:IsLevelAbove(1) and not c:IsLevel(lv)
end
-- ②③效果的target函数：选取自己场上除自身外1只等级不同的战士族怪兽作为对象；注意第54行对象转移校验存在缺陷
function c71549257.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local lv=c:GetLevel()
	-- 【真实脚本缺陷 / YGO304】if chkc then 分支仅检查了 chkc:IsLocation(LOCATION_MZONE) and c71549257.lvfilter(chkc,lv)，缺少单侧控制者限定 chkc:IsControler(tp)（且缺少 chkc~=c 与 SelectTarget 排除自身一致）。当受到对象转移效果影响时，可能将对象错误改指到对方场上的战士族怪兽上，与卡文「以自己场上1只战士族怪兽为对象」及同函数单侧 Duel.IsExistingTarget 矛盾。应补充 chkc:IsControler(tp) and chkc~=c
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c71549257.lvfilter(chkc,lv) end
	-- 发动条件检查：确认自身有等级（lv>0）且自己场上除自身外至少存在1只满足lvfilter的可取对象战士族怪兽
	if chk==0 then return lv>0 and Duel.IsExistingTarget(c71549257.lvfilter,tp,LOCATION_MZONE,0,1,c,lv) end
	-- 向己方玩家发送选择表侧表示的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己场上除自身外选择1只等级不同的战士族怪兽作为效果对象
	Duel.SelectTarget(tp,c71549257.lvfilter,tp,LOCATION_MZONE,0,1,1,c,lv)
end
-- ②③效果操作：若双方均仍为表侧且与效果保持联系且等级不同，则选择其中1只并将另一只的等级变为与它相同；无论等级是否成功变更，均施加本回合非超量怪兽不能攻击宣言的限制
function c71549257.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取②③效果指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsFaceup() and c:IsRelateToEffect(e)
		and tc:IsFaceup() and tc:IsRelateToEffect(e) and not tc:IsLevel(c:GetLevel()) then
		local g=Group.FromCards(c,tc)
		-- 向己方玩家发送选择拥有要变成的等级的卡的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(71549257,2))  --"请选择拥有要变成的等级的卡"
		local sg=g:Select(tp,1,1,nil)
		local tc=sg:GetFirst()
		g:RemoveCard(tc)
		-- 那只怪兽和这张卡的等级变成和那之内的1只的等级相同。（注册EFFECT_CHANGE_LEVEL）
		local e1=Effect.CreateEffect(c)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(tc:GetLevel())
		g:GetFirst():RegisterEffect(e1)
	end
	-- 这个效果的发动后，直到回合结束时自己不用超量怪兽不能攻击宣言。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(c71549257.atktg)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册持续到回合结束时的非超量怪兽不能攻击宣言限制效果
	Duel.RegisterEffect(e2,tp)
end
-- 攻击限制过滤函数：返回该怪兽是否不是超量怪兽（TYPE_XYZ）
function c71549257.atktg(e,c)
	return not c:IsType(TYPE_XYZ)
end
