--エコール・ド・ゾーン
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：回合玩家只对怪兽1只的召唤·反转召唤·特殊召唤成功的场合发动。那只怪兽破坏，那个控制者在那个自身场上把1只「假面衍生物」（魔法师族·暗·1星·攻/守?）特殊召唤。这衍生物攻击力·守备力变成和这个效果破坏的怪兽的各自数值相同，不能直接攻击。
-- ②：表侧表示的这张卡从场上离开的场合场上的「假面衍生物」全部破坏。
function c60514625.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	-- 这个卡名的①的效果1回合只能使用1次。①：回合玩家只对怪兽1只的召唤·反转召唤·特殊召唤成功的场合发动。那只怪兽破坏，那个控制者在那个自身场上把1只「假面衍生物」（魔法师族·暗·1星·攻/守?）特殊召唤。（注：脚本e1漏写了CATEGORY_SPECIAL_SUMMON，见第46行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(60514625,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCountLimit(1,60514625)
	e1:SetCondition(c60514625.tkcon)
	e1:SetTarget(c60514625.tktg)
	e1:SetOperation(c60514625.tkop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- ②：表侧表示的这张卡从场上离开的场合场上的「假面衍生物」全部破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e4:SetCode(EVENT_LEAVE_FIELD_P)
	e4:SetOperation(c60514625.desop)
	c:RegisterEffect(e4)
end
-- 定义效果e1的发动条件函数tkcon：仅当同时召唤的怪兽数量恰好为1只且召唤者是当前回合玩家时返回true
function c60514625.tkcon(e,tp,eg,ep,ev,re,r,rp)
	if #eg~=1 then return false end
	local tc=eg:GetFirst()
	-- 判断该唯一召唤的怪兽tc的召唤玩家是否为当前回合玩家
	return tc:IsSummonPlayer(Duel.GetTurnPlayer())
end
-- 定义效果e1的target函数tktg：将触发召唤的怪兽设为广义对象并声明破坏、衍生物及特殊召唤操作信息
function c60514625.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local tc=eg:GetFirst()
	-- 将事件组eg中的怪兽设为当前连锁处理的对象（不取对象，用于后续IsRelateToEffect判定）
	Duel.SetTargetCard(eg)
	-- 声明当前连锁包含破坏tc的CATEGORY_DESTROY操作信息（数量1）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
	-- 声明当前连锁包含生成衍生物的CATEGORY_TOKEN操作信息（数量1）
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 【真实缺陷 / YGO316】声明当前连锁包含CATEGORY_SPECIAL_SUMMON操作信息（数量1）；但效果e1的SetCategory仅写了CATEGORY_DESTROY+CATEGORY_TOKEN，漏写了CATEGORY_SPECIAL_SUMMON，可能导致依赖IsHasCategory(CATEGORY_SPECIAL_SUMMON)的效果检测或提示无法识别该效果包含特殊召唤。正确写法应为e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 定义效果e1的operation函数tkop：破坏被召唤怪兽，在其控制者场上特召攻守与之相同的「假面衍生物」并赋予不能直接攻击效果
function c60514625.tkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=eg:GetFirst()
	local p=tc:GetControler()
	-- 若tc仍与效果相关且被以效果原因成功破坏
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0
		-- 检查被破坏怪兽控制者p的主要怪兽区是否有空位
		and Duel.GetLocationCount(p,LOCATION_MZONE)>0
		-- 检查玩家p是否可以特殊召唤「假面衍生物」（魔法师族·暗·1星·攻/守?）
		and Duel.IsPlayerCanSpecialSummonMonster(p,60514626,0,TYPES_TOKEN_MONSTER,-2,-2,1,RACE_SPELLCASTER,ATTRIBUTE_DARK) then
		local atk=tc:GetPreviousAttackOnField()
		local def=tc:GetPreviousDefenseOnField()
		-- 创建1只卡号60514626的「假面衍生物」实例
		local token=Duel.CreateToken(tp,60514626)
		-- 由控制者p将其表侧表示特殊召唤到p的场上（分解步骤，需配合SpecialSummonComplete）
		if Duel.SpecialSummonStep(token,0,p,p,false,false,POS_FACEUP) then
			-- 这衍生物攻击力·守备力变成和这个效果破坏的怪兽的各自数值相同，
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK)
			e1:SetValue(atk)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			token:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_SET_DEFENSE)
			e2:SetValue(def)
			token:RegisterEffect(e2)
			-- 不能直接攻击。
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			token:RegisterEffect(e3)
		end
	end
	-- 完成所有SpecialSummonStep的特殊召唤结算
	Duel.SpecialSummonComplete()
end
-- 定义离场破坏函数desop：若本卡离场前为表侧表示，则破坏双方场上所有「假面衍生物」
function c60514625.desop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsFacedown() then return end
	-- 获取双方场上所有卡号为60514626（「假面衍生物」）的卡片组g
	local g=Duel.GetMatchingGroup(Card.IsCode,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,60514626)
	-- 以效果原因破坏场上所有的「假面衍生物」
	Duel.Destroy(g,REASON_EFFECT)
end
