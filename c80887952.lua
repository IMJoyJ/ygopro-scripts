--ヘリオス・デュオ・メギストス
-- 效果：
-- 这张卡可以用自己场上的1只「原始太阳 赫利俄斯」作为祭品特殊召唤。这张卡的攻击力·守备力为从游戏中除外的怪兽卡数量×200的数值。这张卡被战斗破坏送去墓地的场合，结束阶段时攻击力·守备力上升300并特殊召唤。
function c80887952.initial_effect(c)
	-- 这张卡可以用自己场上的1只「原始太阳 赫利俄斯」作为祭品特殊召唤。（通过不入连锁的特殊召唤程序实现）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c80887952.hspcon)
	e1:SetTarget(c80887952.hsptg)
	e1:SetOperation(c80887952.hspop)
	c:RegisterEffect(e1)
	-- 这张卡的攻击力·守备力为从游戏中除外的怪兽卡数量×200的数值。（此处注册攻击力永续效果e2，下一行e3克隆为守备力永续效果；不属于第79行诊断对象）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_SET_ATTACK)
	e2:SetValue(c80887952.value)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_SET_DEFENSE)
	c:RegisterEffect(e3)
	-- 这张卡被战斗破坏送去墓地的场合，结束阶段时攻击力·守备力上升300并特殊召唤。（注意：spop第79行e1及克隆它的e2缺少RESET_DISABLE，存在YGO401缺陷）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(80887952,0))  --"特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1)
	e4:SetCondition(c80887952.spcon)
	e4:SetTarget(c80887952.sptg)
	e4:SetOperation(c80887952.spop)
	c:RegisterEffect(e4)
end
-- 特殊召唤程序的解放怪兽过滤函数：筛选卡号为「原始太阳 赫利俄斯」（54493213）、解放后自己有可用怪兽区且满足控制权/表侧表示要求的卡
function c80887952.hspfilter(c,tp)
	return c:IsCode(54493213)
		-- 检查解放该怪兽后自己怪兽区至少有1个空位，且目标为自己控制的怪兽或表侧表示的怪兽（兼容灵魂交错等可解放对方怪兽的效果）
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 特殊召唤程序的条件检查函数：若c为nil则返回true，否则调用CheckReleaseGroupEx检查是否存在符合hspfilter条件的1只可解放怪兽
function c80887952.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 以特殊召唤原因（REASON_SPSUMMON）检查场上是否存在至少1只满足hspfilter条件的可解放「原始太阳 赫利俄斯」（不包含手卡）
	return Duel.CheckReleaseGroupEx(tp,c80887952.hspfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 特殊召唤程序的目标选择函数：获取符合条件的可解放怪兽组，让玩家选择1只解放并存入LabelObject（支持取消选择）
function c80887952.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取以特殊召唤原因可解放的场上怪兽组并按hspfilter过滤出「原始太阳 赫利俄斯」
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c80887952.hspfilter,nil,tp)
	-- 向召唤者tp发送「请选择要解放的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤程序的操作函数：取出LabelObject中选中的怪兽并将其作为特殊召唤代价解放
function c80887952.hspop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤原因（REASON_SPSUMMON）解放选中的「原始太阳 赫利俄斯」
	Duel.Release(g,REASON_SPSUMMON)
end
-- 攻守计算过滤函数：筛选表侧表示（不包含里侧除外）的怪兽卡
function c80887952.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end
-- 攻守数值计算函数：统计双方除外区中所有符合filter条件的表侧怪兽数量并乘以200
function c80887952.value(e,c)
	-- 获取双方除外区（LOCATION_REMOVED）内表侧表示怪兽的总数量×200作为自身攻击力/守备力
	return Duel.GetMatchingGroupCount(c80887952.filter,c:GetControler(),LOCATION_REMOVED,LOCATION_REMOVED,nil)*200
end
-- ③效果的发动条件函数：确认这张卡因战斗破坏（REASON_BATTLE）送去墓地，且送墓的回合等于当前回合数
function c80887952.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定这张卡的离场原因为战斗破坏（REASON_BATTLE）且其TurnID等于当前回合数（限定在被战破当回合的结束阶段触发）
	return e:GetHandler():IsReason(REASON_BATTLE) and e:GetHandler():GetTurnID()==Duel.GetTurnCount()
end
-- ③效果的目标函数：发动前检查自己主要怪兽区有空位且自身可被正常特殊召唤，并登记特殊召唤操作信息
function c80887952.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己主要怪兽区存在至少1个可用空位（配合下行的IsCanBeSpecialSummoned判定）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记CATEGORY_SPECIAL_SUMMON操作信息，目标为墓地中的这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ③效果的处理函数：使用SpecialSummonStep将自身表侧特殊召唤，并在成功时为自身注册攻击力·守备力各上升300的效果，最后完成特殊召唤（注意：第79行e1及克隆它的e2缺少RESET_DISABLE，存在YGO401缺陷）
function c80887952.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身仍与效果有联系后，调用SpecialSummonStep以表侧表示特殊召唤自身到自己场上（与末尾SpecialSummonComplete配对以在出场前附加攻守增益）
	if c:IsRelateToEffect(e) and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
		-- 攻击力·守备力上升300（此e1负责攻击力+300，第81行e2克隆e1负责守备力+300；注意第79行SetReset缺少RESET_DISABLE，见诊断注释）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(300)
		-- 【真实缺陷 / YGO401】③效果在墓地发动并特召自身时，以Effect.CreateEffect(c)创建并注册给自身（owner==handler==c）的EFFECT_UPDATE_ATTACK效果e1（以及第81行克隆e1的EFFECT_UPDATE_DEFENSE效果e2），均未设EFFECT_FLAG_SINGLE_RANGE或EFFECT_FLAG_CANNOT_DISABLE，且SetReset缺少RESET_DISABLE。按官方FAQ 18191通用裁定，仅作用于自身且由自身效果赋予的攻守增减在无限泡影/效果遮蒙者等临时无效期间失效后不应再于无效结束时恢复；在ocgcore（effect.cpp:76、card.cpp:2166）中缺少RESET_DISABLE会导致无效解除后e1/e2重新生效、攻守+300错误回弹。正确写法：e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		c:RegisterEffect(e2)
	end
	-- 完成SpecialSummonStep开启的特殊召唤流程并触发相关召唤成功时点
	Duel.SpecialSummonComplete()
end
