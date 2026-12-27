--ギミック・パペット－テラー・ベビー
-- 效果：
-- ①：这张卡召唤成功时，以「机关傀儡-恐怖婴儿」以外的自己墓地1只「机关傀儡」怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
-- ②：把墓地的这张卡除外才能发动。这个回合，对方不能对应自己的「机关傀儡」怪兽的效果的发动把魔法·陷阱·怪兽的效果发动。
function c43598843.initial_effect(c)
	-- ①：这张卡召唤成功时，以「机关傀儡-恐怖婴儿」以外的自己墓地1只「机关傀儡」怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(43598843,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c43598843.sptg)
	e1:SetOperation(c43598843.spop)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。这个回合，对方不能对应自己的「机关傀儡」怪兽的效果的发动把魔法·陷阱·怪兽的效果发动。【存在真实脚本缺陷 / YGO323：第20行误将e2:SetTarget写成e2:SetOperation，被第21行覆盖，导致target检查完全失效】
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43598843,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	-- ②效果的发动代价：将墓地的这张卡除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetOperation(c43598843.target)
	-- 【真实脚本缺陷 / YGO323】注册②效果的处理函数c43598843.operation，但前一行（第20行）误写成了e2:SetOperation(c43598843.target)而非e2:SetTarget(c43598843.target)，后一次SetOperation直接覆盖前值，导致c43598843.target从未被注册、成为死函数；实际影响是同回合内即使已适用该效果（FlagEffect已存在），玩家仍可重复发动多张同名卡的②效果；正确做法是将第20行改为e2:SetTarget(c43598843.target)
	e2:SetOperation(c43598843.operation)
	c:RegisterEffect(e2)
end
-- ①效果的苏生对象筛选：自己墓地中属于「机关傀儡」(0x1083)字段、卡名不是「机关傀儡-恐怖婴儿」(43598843)、且能被守备表示特殊召唤的怪兽
function c43598843.spfilter(c,e,tp)
	return c:IsSetCard(0x1083) and not c:IsCode(43598843) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果的目标与条件检查：取自己墓地1只符合条件的「机关傀儡」怪兽为对象
function c43598843.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c43598843.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否至少有1个空位可供特殊召唤
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只满足spfilter的「机关傀儡」怪兽作为可取对象
		and Duel.IsExistingTarget(c43598843.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动玩家提示选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家从自己墓地选择1只符合条件的「机关傀儡」怪兽作为本次连锁对象
	local g=Duel.SelectTarget(tp,c43598843.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记本次连锁的特殊召唤操作信息（对象为所选墓地怪兽g）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理：若对象怪兽仍与效果相关联，则将其表侧守备表示特殊召唤到自己场上
function c43598843.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- ②效果的原定目标/条件检查函数（因第20行误写为SetOperation被第21行覆盖，实际从未生效）
function c43598843.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 原定发动条件：确认本回合玩家尚未适用过该标识效果（因第20行笔误，实际运行时不会被调用）
	if chk==0 then return Duel.GetFlagEffect(tp,43598843)==0 end
end
-- ②效果的处理函数：注册一个持续至回合结束的全局连续效果与玩家标识效果，限制对方连锁自己的「机关傀儡」怪兽效果
function c43598843.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，对方不能对应自己的「机关傀儡」怪兽的效果的发动把魔法·陷阱·怪兽的效果发动。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAINING)
	e1:SetOperation(c43598843.actop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将限制对方连锁的连续效果e1注册给发动玩家tp
	Duel.RegisterEffect(e1,tp)
	-- 为发动玩家tp注册持续至回合结束的标识效果43598843，用于标记本回合已适用该封连锁效果
	Duel.RegisterFlagEffect(tp,43598843,RESET_PHASE+PHASE_END,0,1)
end
-- 连续效果的处理：每当有效果发动时，若为自己发动的「机关傀儡」怪兽效果，则设置连锁限制
function c43598843.actop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if re:IsActiveType(TYPE_MONSTER) and rc:IsSetCard(0x1083) and ep==tp then
		-- 调用Duel.SetChainLimit施加当前连锁的连锁限制，阻止对方对应发动效果
		Duel.SetChainLimit(c43598843.chainlm)
	end
end
-- 连锁限制判定函数：仅当试图连锁的玩家rp与发动原效果的玩家tp相同时返回true，即对方不能连锁
function c43598843.chainlm(e,rp,tp)
	return tp==rp
end
