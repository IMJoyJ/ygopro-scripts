--RR－ペイン・レイニアス
-- 效果：
-- 这个卡名的效果1回合只能使用1次，把这张卡作为超量召唤的素材的场合，不是鸟兽族怪兽的超量召唤不能使用。
-- ①：这张卡在手卡存在的场合，以自己场上1只「急袭猛禽」怪兽为对象才能发动。自己受到那只怪兽的攻击力或守备力之内较低方数值的伤害，这张卡特殊召唤。这个效果特殊召唤的这张卡的等级变成和作为对象的怪兽的等级相同。
function c46589034.initial_effect(c)
	-- ①：这张卡在手卡存在的场合，以自己场上1只「急袭猛禽」怪兽为对象才能发动。自己受到那只怪兽的攻击力或守备力之内较低方数值的伤害，这张卡特殊召唤。这个效果特殊召唤的这张卡的等级变成和作为对象的怪兽的等级相同。（注意：脚本e1:SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_DAMAGE，属YGO402真实缺陷。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,46589034)
	e1:SetTarget(c46589034.sptg)
	e1:SetOperation(c46589034.spop)
	c:RegisterEffect(e1)
	-- 把这张卡作为超量召唤的素材的场合，不是鸟兽族怪兽的超量召唤不能使用。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	e2:SetValue(c46589034.xyzlimit)
	c:RegisterEffect(e2)
end
-- 定义过滤函数cfilter，筛选己方场上表侧表示、等级≥1、攻击力≥1且守备力≥1的「急袭猛禽」怪兽。
function c46589034.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xba) and c:IsLevelAbove(1) and c:IsAttackAbove(1) and c:IsDefenseAbove(1)
end
-- 定义①效果的发动合法性检查函数sptg，校验对象怪兽、空格、能否特殊召唤以及自己是否未受“效果伤害变为0”效果影响。
function c46589034.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c46589034.cfilter(chkc) end
	-- 检查己方怪兽区域是否存在满足cfilter条件且可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c46589034.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 且检查己方怪兽区域是否有可用空格。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 且检查己方未受到“效果伤害变成0”的效果影响（EFFECT_NO_EFFECT_DAMAGE）。
		and not Duel.IsPlayerAffectedByEffect(tp,EFFECT_NO_EFFECT_DAMAGE) end
	-- 向发动玩家发送提示信息，提示选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动玩家选择己方怪兽区域1只满足cfilter条件的怪兽作为对象。
	local g=Duel.SelectTarget(tp,c46589034.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
	local tc=g:GetFirst()
	local atk=tc:GetAttack()
	local def=tc:GetDefense()
	local val=math.min(atk,def)
	-- 登记特殊召唤本卡自身的OperationInfo。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	-- 登记己方受到伤害数值为val（对象怪兽攻守较低值）的OperationInfo。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,0,0,tp,val)
end
-- 定义①效果的处理函数spop：计算对象攻守较低值并给与己方效果伤害，若实际造成伤害且本卡与效果有联系，则特殊召唤本卡并变更等级。
function c46589034.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取作为对象的「急袭猛禽」怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsFacedown() or not tc:IsRelateToEffect(e) then return end
	local atk=tc:GetAttack()
	local def=tc:GetDefense()
	local val=math.min(atk,def)
	-- 给与己方val点效果伤害；若实际受到伤害不为0且本卡仍与效果有联系，则继续特殊召唤。【真实缺陷/YGO402】本行在效果处理时调用了Duel.Damage(tp,val,REASON_EFFECT)，且sptg第38行也已登记SetOperationInfo(0,CATEGORY_DAMAGE,...)，但e1:SetCategory(CATEGORY_SPECIAL_SUMMON)漏写了CATEGORY_DAMAGE，会影响依赖SetCategory的连锁检测与AI判定；应改为e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)。
	if Duel.Damage(tp,val,REASON_EFFECT)~=0 and c:IsRelateToEffect(e) then
		-- 使用SpecialSummonStep将本卡以表侧表示特殊召唤至己方场上，以便在结算完成前施加等级变更效果。
		if Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
			-- 这个效果特殊召唤的这张卡的等级变成和作为对象的怪兽的等级相同。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CHANGE_LEVEL)
			e1:SetValue(tc:GetLevel())
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			c:RegisterEffect(e1)
		end
		-- 结束特殊召唤的分步过程并触发特殊召唤成功相关时点。
		Duel.SpecialSummonComplete()
	end
end
-- 定义超量素材限制函数xyzlimit，当尝试作为非鸟兽族怪兽的超量素材时返回true（禁止）。
function c46589034.xyzlimit(e,c)
	if not c then return false end
	return not c:IsRace(RACE_WINDBEAST)
end
