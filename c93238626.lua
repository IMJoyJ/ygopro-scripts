--ドン・サウザンドの玉座
-- 效果：
-- 对方的结束阶段时，自己回复那个回合受到战斗伤害的次数×500基本分。此外，自己场上的名字带有「混沌No.」以外的「No.」的怪兽成为攻击对象时，可以通过把这张卡送去墓地让那次攻击无效。那之后，把持有和那只自己怪兽相同「No.」数字的名字带有「混沌No.」的怪兽在那只怪兽上面重叠当作超量召唤从额外卡组特殊召唤。「上千主上的玉座」在自己场上只能有1张表侧表示存在。
function c93238626.initial_effect(c)
	c:SetUniqueOnField(1,0,93238626)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- 对方的结束阶段时，自己回复那个回合受到战斗伤害的次数×500基本分。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(93238626,0))  --"回复"
	e2:SetCategory(CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c93238626.reccon)
	e2:SetTarget(c93238626.rectg)
	e2:SetOperation(c93238626.recop)
	c:RegisterEffect(e2)
	-- 此外，自己场上的名字带有「混沌No.」以外的「No.」的怪兽成为攻击对象时，可以通过把这张卡送去墓地让那次攻击无效。那之后，把持有和那只自己怪兽相同「No.」数字的名字带有「混沌No.」的怪兽在那只怪兽上面重叠当作超量召唤从额外卡组特殊召唤。[缺陷/YGO316] e3初始化时漏写了e3:SetCategory(CATEGORY_SPECIAL_SUMMON)，但c93238626.sptg顶层无条件声明了CATEGORY_SPECIAL_SUMMON的OperationInfo，依赖SetCategory判定的效果或检查可能无法识别其为特殊召唤效果；应补充e3:SetCategory(CATEGORY_SPECIAL_SUMMON)。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(93238626,1))  --"攻击无效特殊召唤"
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_BE_BATTLE_TARGET)
	e3:SetCondition(c93238626.spcon)
	e3:SetCost(c93238626.spcost)
	e3:SetTarget(c93238626.sptg)
	e3:SetOperation(c93238626.spop)
	c:RegisterEffect(e3)
	if not c93238626.global_check then
		c93238626.global_check=true
		-- （全局监听注册）监听双方玩家每次受到战斗伤害的次数以供对方的结束阶段回复基本分；并包含②③效果的完整实现。
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_BATTLE_DAMAGE)
		ge1:SetOperation(c93238626.checkop)
		-- 在全局注册用于记录每回合战斗伤害次数的连续监听效果ge1。
		Duel.RegisterEffect(ge1,0)
	end
end
-- 战斗伤害监听回调：每当有玩家受到战斗伤害时，为受伤害玩家ep添加1个本回合结束时重置的标识计数。
function c93238626.checkop(e,tp,eg,ep,ev,re,r,rp)
	-- 给受到战斗伤害的玩家ep注册1个带93238626标识、在结束阶段重置的Flag计数。
	Duel.RegisterFlagEffect(ep,93238626,RESET_PHASE+PHASE_END,0,1)
end
-- 回复效果的发动条件：仅在对方的结束阶段满足（当前回合玩家不是自己tp）。
function c93238626.reccon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否不是自己（即是否为对方回合）。
	return Duel.GetTurnPlayer()~=tp
end
-- 回复效果的目标函数：必发效果始终返回true，统计本回合自己受到战斗伤害的次数并设置回复对象与操作信息。
function c93238626.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取自己本回合已记录的战斗伤害次数（Flag计数）。
	local ct=Duel.GetFlagEffect(tp,93238626)
	-- 将当前连锁的对象玩家设置为自己tp。
	Duel.SetTargetPlayer(tp)
	-- 向系统声明本次效果将使自己回复ct×500基本分的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,ct*500)
end
-- 回复效果的处理函数：读取对象玩家并按当前回合已受到的战斗伤害次数×500回复基本分。
function c93238626.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象玩家p。
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 重新读取自己本回合已记录的战斗伤害次数（Flag计数）。
	local ct=Duel.GetFlagEffect(tp,93238626)
	-- 以效果原因让对象玩家p回复ct×500点基本分。
	Duel.Recover(p,ct*500,REASON_EFFECT)
end
-- 攻击无效并超量特召效果的发动条件：被攻击怪兽必须表侧表示、属于自己控制，且是「混沌No.」以外的「No.」怪兽。
function c93238626.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前战斗中的攻击对象怪兽at。
	local at=Duel.GetAttackTarget()
	return at:IsFaceup() and at:IsControler(tp) and at:IsSetCard(0x48) and not at:IsSetCard(0x1048)
end
-- 攻击无效并超量特召效果的代价函数：检查并将场上的这张卡自身送去墓地作为发动代价。
function c93238626.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 作为发动代价将这张卡自身从场上送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 额外卡组超量怪兽过滤函数：检查No.数字相同、卡名带「混沌No.」、原怪兽可作其超量素材、可当作超量召唤特殊召唤且有合法额外怪兽区空位。
function c93238626.filter(c,e,tp,mc,no)
	-- 检查候选卡c的No.编号与被攻击怪兽相同、属于「混沌No.」且mc可以作为c的超量素材。
	return aux.GetXyzNumber(c)==no and c:IsSetCard(0x1048) and mc:IsCanBeXyzMaterial(c)
		-- 检查候选卡c可以被当作超量召唤特殊召唤，且mc离场后自己场上仍有合法的额外怪兽召唤空位。
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 攻击无效并超量特召效果的目标检查：检查被攻击的「No.」怪兽有编号、满足必须作为超量素材的限制，且额外卡组存在可叠放特召的对应「混沌No.」。
function c93238626.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取当前战斗中的攻击对象怪兽at。
		local at=Duel.GetAttackTarget()
		-- 读取攻击对象怪兽at的No.数字编号。
		local no=aux.GetXyzNumber(at)
		-- 检查该怪兽有合法No.编号且满足EFFECT_MUST_BE_XMATERIAL的强制素材校验。
		return no and aux.MustMaterialCheck(at,tp,EFFECT_MUST_BE_XMATERIAL)
			-- 检查自己额外卡组是否存在满足c93238626.filter条件的对应「混沌No.」怪兽。
			and Duel.IsExistingMatchingCard(c93238626.filter,tp,LOCATION_EXTRA,0,1,nil,e,tp,at,no)
	end
	-- [缺陷/YGO316] 此处无条件声明了CATEGORY_SPECIAL_SUMMON操作信息，但所属效果e3在initial_effect中漏写了e3:SetCategory(CATEGORY_SPECIAL_SUMMON)，可能导致依赖Effect:IsHasCategory(CATEGORY_SPECIAL_SUMMON)的卡片或引擎检测无法识别e3为特殊召唤效果。应在e3初始化时补充e3:SetCategory(CATEGORY_SPECIAL_SUMMON)。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 攻击无效并超量特召效果的处理函数：先使该次攻击无效，确认攻击对象仍合法后从额外卡组选择同编号的「混沌No.」叠放其上当作超量召唤特殊召唤。
function c93238626.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试使当前攻击无效；若无效失败则终止后续处理。
	if not Duel.NegateAttack() then return end
	-- 获取当前战斗中的攻击对象怪兽tc。
	local tc=Duel.GetAttackTarget()
	-- 再次检查tc是否满足EFFECT_MUST_BE_XMATERIAL的强制素材限制。
	if not aux.MustMaterialCheck(tc,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	-- 重新读取攻击对象怪兽tc的No.数字编号。
	local no=aux.GetXyzNumber(tc)
	if tc:IsFacedown() or not tc:IsRelateToBattle() or tc:IsControler(1-tp) or tc:IsImmuneToEffect(e) or not no then return end
	-- 向自己玩家发送“请选择要特殊召唤的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己额外卡组选择1只满足c93238626.filter条件的对应「混沌No.」怪兽。
	local g=Duel.SelectMatchingCard(tp,c93238626.filter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tc,no)
	local sc=g:GetFirst()
	if sc then
		local mg=tc:GetOverlayGroup()
		if mg:GetCount()~=0 then
			-- 将原攻击对象tc原本持有的超量素材转移到sc下方作为叠放素材。
			Duel.Overlay(sc,mg)
		end
		sc:SetMaterial(Group.FromCards(tc))
		-- 将原攻击对象tc自身叠放到sc下方作为超量素材。
		Duel.Overlay(sc,Group.FromCards(tc))
		-- 将选中的「混沌No.」怪兽sc当作超量召唤以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
		sc:CompleteProcedure()
	end
end
