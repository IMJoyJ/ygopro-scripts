--呪眼の眷属 カトブレパス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己场上1张「咒眼」魔法·陷阱卡为对象才能发动。直到下个回合的结束时，那张卡只有1次不会被对方的效果破坏。
-- ②：这张卡在墓地存在，自己场上有「咒眼之眷属 卡托布莱帕斯」以外的「咒眼」怪兽存在的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
function c45955628.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。 ①：以自己场上1张「咒眼」魔法·陷阱卡为对象才能发动。直到下个回合的结束时，那张卡只有1次不会被对方的效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(45955628,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,45955628)
	e1:SetTarget(c45955628.indtg)
	e1:SetOperation(c45955628.indop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。 ②：这张卡在墓地存在，自己场上有「咒眼之眷属 卡托布莱帕斯」以外的「咒眼」怪兽存在的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(45955628,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,45955629)
	e2:SetCondition(c45955628.spcon)
	e2:SetTarget(c45955628.sptg)
	e2:SetOperation(c45955628.spop)
	c:RegisterEffect(e2)
end
-- 过滤条件：字段含「咒眼」（0x129）的表侧表示魔法或陷阱卡
function c45955628.tgfilter(c)
	return c:IsSetCard(0x129) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsFaceup()
end
-- 效果①的发动检测与取对象处理：校验自己场上存在表侧表示的「咒眼」魔法·陷阱卡并选择 1 张作为对象（注：第 31 行 chkc 校验缺少位置限定，见诊断）
function c45955628.indtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 / YGO304】对象转移校验 if chkc 分支仅判断了 chkc:IsControler(tp) 和 tgfilter(chkc)，缺少 chkc:IsOnField()（或 chkc:IsLocation(LOCATION_ONFIELD)），与第 32 行 Duel.IsExistingTarget 限定的 LOCATION_ONFIELD 不一致。核对 ocgcore（libcard.cpp:2643），IsFaceup 仅检查 POS_FACEUP，表侧除外区的「咒眼」魔法·陷阱卡也会返回 true。因此当暗迁士等效果转移对象时，可能非法转至除外区的表侧「咒眼」魔法·陷阱卡。正确做法：补充 chkc:IsOnField()（或 chkc:IsLocation(LOCATION_ONFIELD)）。
	if chkc then return chkc:IsControler(tp) and c45955628.tgfilter(chkc) end
	-- 发动条件检测：检查自己场上（LOCATION_ONFIELD）是否存在至少 1 张表侧表示的「咒眼」魔法·陷阱卡可成为对象
	if chk==0 then return Duel.IsExistingTarget(c45955628.tgfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 向玩家发出提示信息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己场上选择 1 张表侧表示的「咒眼」魔法·陷阱卡作为对象
	Duel.SelectTarget(tp,c45955628.tgfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
end
-- 效果①的处理函数：若对象仍与效果有联系，则赋予其直到下个回合结束时仅有 1 次不会被对方效果破坏的抗性
function c45955628.indop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第 1 个对象卡片
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 直到下个回合的结束时，那张卡只有1次不会被对方的效果破坏。（注：indval 第 50 行存在 YGO104 缺陷）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_NO_TURN_RESET)
		e1:SetCountLimit(1)
		e1:SetValue(c45955628.indval)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		tc:RegisterEffect(e1)
	end
end
-- EFFECT_INDESTRUCTABLE_COUNT 的适用条件回调：判定本次破坏是否属于对方的效果破坏（注：第 50 行使用 rp~= 有边界缺陷，见诊断）
function c45955628.indval(e,re,r,rp)
	-- 【真实缺陷 / YGO104】判定「对方的效果破坏」使用了 rp~=e:GetHandlerPlayer() 而非 rp==1-e:GetHandlerPlayer()。核对 ocgcore，EFFECT_INDESTRUCTABLE_COUNT 传入的 rp 为 pcard->current.reason_player（operations.cpp:3520,3731）；在战斗破坏代替等场景下（processor.cpp:3120），引擎会以 REASON_EFFECT|REASON_REPLACE 且 reason_player=PLAYER_NONE（值为 2）调用 destroy，此时 operations.cpp:214 会写入 current.reason_player=PLAYER_NONE。rp~=e:GetHandlerPlayer() 会误判为 true，导致非对方玩家原因的效果破坏也错误触发并消耗唯一 1 次抗性。正确做法：改为 rp==1-e:GetHandlerPlayer()。
	return bit.band(r,REASON_EFFECT)~=0 and rp~=e:GetHandlerPlayer()
end
-- 过滤条件：自己场上表侧表示的「咒眼之眷属 卡托布莱帕斯」以外的「咒眼」怪兽
function c45955628.spcfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x129) and not c:IsCode(45955628)
end
-- 效果②的发动条件：自己怪兽区存在至少 1 只其他卡名的表侧表示「咒眼」怪兽
function c45955628.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在满足 spcfilter 的表侧表示「咒眼」怪兽
	return Duel.IsExistingMatchingCard(c45955628.spcfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 效果②的发动检测：检查自己怪兽区是否有空位且墓地的这张卡可以被正常特殊召唤
function c45955628.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动条件检测：检查自己怪兽区是否至少有 1 个可用格子
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计将这张卡本身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 效果②的处理函数：从墓地以表侧表示特殊召唤自身，成功后为其附加离场时除外的重定向效果
function c45955628.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若自身仍与效果有联系且成功将其以表侧表示特殊召唤到自己怪兽区，则进入附加离场除外效果的分支
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
