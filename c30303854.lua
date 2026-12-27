--ラヴァル・アーチャー
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡召唤成功的场合发动。这个回合，自己在通常召唤外加上只有1次，自己主要阶段可以把1只「熔岩」怪兽召唤。
-- ②：这张卡在墓地存在的场合，以自己场上1只炎属性怪兽为对象才能发动。那只怪兽破坏，这张卡守备表示特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。这个回合，自己不是炎属性怪兽不能特殊召唤。
function c30303854.initial_effect(c)
	-- ①：这张卡召唤成功的场合发动。这个回合，自己在通常召唤外加上只有1次，自己主要阶段可以把1只「熔岩」怪兽召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(30303854,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetOperation(c30303854.sumop)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，以自己场上1只炎属性怪兽为对象才能发动。那只怪兽破坏，这张卡守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(30303854,1))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,30303854)
	e2:SetTarget(c30303854.sptg)
	e2:SetOperation(c30303854.spop)
	c:RegisterEffect(e2)
end
-- 定义①效果的处理函数：检查本回合是否已经获得过同效果的追加通常召唤权，若未获得则注册追加召唤「熔岩」怪兽的场地效果与玩家标识效果。
function c30303854.sumop(e,tp,eg,ep,ev,re,r,rp)
	-- 若玩家本回合已经通过该卡名获得过此追加通常召唤效果（GetFlagEffect~=0），则不重复注册直接返回。
	if Duel.GetFlagEffect(tp,30303854)~=0 then return end
	-- 这个回合，自己在通常召唤外加上只有1次，自己主要阶段可以把1只「熔岩」怪兽召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(30303854,2))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
	e1:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
	-- 限制该追加召唤效果仅适用于卡名含有「熔岩」（字段0x39）的怪兽。
	e1:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x39))
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家 tp 注册这个持续到回合结束时的追加通常召唤效果。
	Duel.RegisterEffect(e1,tp)
	-- 为玩家 tp 注册持续到回合结束时的标识效果，用于防止同名效果在同一回合叠加多次追加通常召唤权。
	Duel.RegisterFlagEffect(tp,30303854,RESET_PHASE+PHASE_END,0,1)
end
-- 定义②效果的对象过滤函数：筛选自己场上表侧表示的炎属性怪兽，且该怪兽离开后自己怪兽区域至少有1个空位可供特殊召唤。
function c30303854.cfilter(c,tp)
	-- 确认对象卡为表侧表示、属性为炎，并且通过 Duel.GetMZoneCount(tp,c)>0 校验破坏该怪兽后存在可用怪兽区格子。
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE) and Duel.GetMZoneCount(tp,c)>0
end
-- 定义②效果的发动处理（Target）函数：检查场上存在可破坏的炎属性怪兽且自身可特殊召唤，然后选择1只炎属性怪兽为对象并登记破坏与特殊召唤信息。
function c30303854.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c30303854.cfilter(chkc,tp) end
	local c=e:GetHandler()
	-- 在发动前检查（chk==0）时，确认自己场上存在至少1只符合条件的炎属性怪兽可作为效果对象。
	if chk==0 then return Duel.IsExistingTarget(c30303854.cfilter,tp,LOCATION_MZONE,0,1,nil,tp)
		-- 【确认脚本缺陷 YGO311 / Warning】检查这张卡能否被效果 e 特殊召唤。缺陷原因：省略了第6个参数 sumpos，按 ocgcore/libcard.cpp 默认值为 POS_FACEUP（同时包含攻击表示与守备表示），但本效果的 Operation 严格以守备表示（POS_FACEUP_DEFENSE）特殊召唤。实战影响：在存在禁止守备表示特殊召唤的表示形式封锁效果时，chk==0 可能误判为可以发动。正确思路：显式传入 POS_FACEUP_DEFENSE，即 c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)。
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向发动玩家发送选择提示信息：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家选择自己场上1只符合条件的炎属性怪兽作为本效果的对象。
	local g=Duel.SelectTarget(tp,c30303854.cfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 登记当前连锁的破坏操作信息：破坏所选的对象怪兽 g（1只）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 登记当前连锁的特殊召唤操作信息：特殊召唤这张卡 c（1只）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 定义②效果的效果处理（Operation）函数：破坏对象怪兽并守备表示特殊召唤自身，成功特召后赋予离场除外效果，并施加本回合只能特召炎属性怪兽的誓约限制。
function c30303854.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	-- 确认对象怪兽仍与效果关联，并尝试以效果将其破坏（REASON_EFFECT）。
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0
		-- 确认破坏成功且这张卡仍与效果关联后，将其以表侧守备表示（POS_FACEUP_DEFENSE）特殊召唤到自己场上。
		and c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE)~=0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		c:RegisterEffect(e1,true)
	end
	-- 这个回合，自己不是炎属性怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c30303854.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家 tp 注册持续到回合结束时的特殊召唤限制效果（无论前面破坏或苏生是否成功均会适用）。
	Duel.RegisterEffect(e1,tp)
end
-- 定义特殊召唤限制的过滤函数：禁止特殊召唤非炎属性的怪兽。
function c30303854.splimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_FIRE)
end
