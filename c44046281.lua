--ディメンション・ゲート
-- 效果：
-- 这张卡的发动时，选择自己场上1只怪兽表侧表示从游戏中除外。此外，对方怪兽的直接攻击宣言时，可以把场上表侧表示存在的这张卡送去墓地。这张卡被送去墓地的场合，可以把这张卡的效果除外的怪兽特殊召唤。
function c44046281.initial_effect(c)
	-- 这张卡的发动时，选择自己场上1只怪兽表侧表示从游戏中除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c44046281.target)
	e1:SetOperation(c44046281.operation)
	c:RegisterEffect(e1)
	-- 此外，对方怪兽的直接攻击宣言时，可以把场上表侧表示存在的这张卡送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(44046281,0))  --"送去墓地"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c44046281.tgcon)
	e2:SetTarget(c44046281.tgtg)
	e2:SetOperation(c44046281.tgop)
	c:RegisterEffect(e2)
	-- 这张卡被送去墓地的场合，可以把这张卡的效果除外的怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(44046281,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetCondition(c44046281.spcon)
	e2:SetTarget(c44046281.sptg)
	e2:SetOperation(c44046281.spop)
	c:RegisterEffect(e2)
end
-- 发动时除外效果的目标函数：校验合法性、提示并选择自己怪兽区1只可除外的怪兽并设置操作信息
function c44046281.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsAbleToRemove() end
	-- 校验自己怪兽区是否存在至少1只可以被除外的怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动方玩家发送“请选择要除外的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 选择自己怪兽区1只可除外的怪兽并设为当前连锁对象，存入卡片组g
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置当前连锁的除外操作信息（对象为g，数量为1）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 发动时除外效果的处理函数：将对象怪兽表侧除外后与本卡建立永续对象关系
function c44046281.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的唯一效果对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 检查本卡与对象怪兽均仍与本效果有联系后，将对象表侧因效果除外并确认其已进入除外区
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_REMOVED) then
		c:SetCardTarget(tc)
	end
end
-- 直接攻击宣言送墓效果的条件函数：判断是否由对方发起直接攻击
function c44046281.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查攻击承受方不是自己且当前没有攻击对象怪兽（即为对方怪兽的直接攻击宣言）
	return ep~=tp and Duel.GetAttackTarget()==nil
end
-- 送墓效果的目标函数：始终可发动并设置将本卡送去墓地的操作信息
function c44046281.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的送去墓地操作信息（对象为本卡自身，数量为1）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,e:GetHandler(),1,0,0)
end
-- 送墓效果的处理函数：确认本卡仍与本效果有联系后，将本卡因效果送去墓地
function c44046281.tgop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 【真实缺陷/YGO402】此处调用了Duel.SendtoGrave将本卡送去墓地且tgtg已设置CATEGORY_TOGRAVE操作信息，但initial_effect中首个e2效果完全漏写了SetCategory(CATEGORY_TOGRAVE)，会导致依赖GetCategory()判定送墓效果的卡/AI无法识别；应在该效果注册处补上e2:SetCategory(CATEGORY_TOGRAVE)（另注：第22行重复使用了局部变量名local e2，虽已分别注册无运行时问题，但建议改为e3以提升可读性）
		Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT)
	end
end
-- 离场特召效果的条件函数：检查本卡是否处于墓地且仍记录着永续对象怪兽，若是则存入LabelObject
function c44046281.spcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	if tc and e:GetHandler():IsLocation(LOCATION_GRAVE) then
		e:SetLabelObject(tc)
		return true
	end
	return false
end
-- 离场特召效果的目标函数：校验自己怪兽区有空位且LabelObject记录的怪兽可被特殊召唤，并设置目标与操作信息
function c44046281.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetLabelObject()
	-- 检查自己怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and tc and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 将待特殊召唤的除外怪兽设置为当前连锁的对象卡
	Duel.SetTargetCard(tc)
	-- 设置当前连锁的特殊召唤操作信息（对象为tc，数量为1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tc,1,0,0)
end
-- 离场特召效果的处理函数：确认对象怪兽仍与本效果有联系后将其表侧特殊召唤到自己场上
function c44046281.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一效果对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示通常特殊召唤到自己怪兽区
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
