--No.71 リバリアン・シャーク
-- 效果：
-- 3星怪兽×2
-- ①：1回合1次，以「No.71 海异鲨」以外的自己墓地1只「No.」超量怪兽为对象才能发动。那只怪兽特殊召唤，把这张卡1个超量素材在那只怪兽下面重叠作为超量素材。
-- ②：这张卡被送去墓地的场合才能发动。从卡组选1张「升阶魔法」魔法卡在卡组最上面放置。
function c59479050.initial_effect(c)
	c:EnableReviveLimit()
	-- 定义超量召唤手续：需要2只3星怪兽作为素材。
	aux.AddXyzProcedure(c,nil,3,2)
	-- ①：1回合1次，以「No.71 海异鲨」以外的自己墓地1只「No.」超量怪兽为对象才能发动。那只怪兽特殊召唤，把这张卡1个超量素材在那只怪兽下面重叠作为超量素材。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(59479050,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1)
	e1:SetCondition(c59479050.spcon)
	e1:SetTarget(c59479050.sptg)
	e1:SetOperation(c59479050.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡被送去墓地的场合才能发动。从卡组选1张「升阶魔法」魔法卡在卡组最上面放置。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(59479050,2))  --"卡组检索"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetTarget(c59479050.tdtg)
	e2:SetOperation(c59479050.tdop)
	c:RegisterEffect(e2)
end
-- 登记本卡的「No.」编号为 71（供其他关联卡片查询）。
aux.xyz_number[59479050]=71
-- ①效果的发动条件函数：检查这张卡当前至少拥有1个超量素材。
function c59479050.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetOverlayCount()>0
end
-- 苏生目标过滤函数：筛选卡名不为「No.71 海异鲨」、卡名含「No.」(0x48)的超量怪兽且可被特殊召唤的怪兽。
function c59479050.spfilter(c,e,tp)
	return c:IsSetCard(0x48) and c:IsType(TYPE_XYZ) and not c:IsCode(59479050) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的 target 函数：校验对象转移条件、检查怪兽区空位及墓地存在可苏生的「No.」超量怪兽，选择1只为对象并设置特殊召唤操作信息。
function c59479050.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c59479050.spfilter(chkc,e,tp) end
	-- 发动前提检查：自己怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己墓地存在至少1只符合 s.spfilter 条件的「No.」超量怪兽可作为对象。
		and Duel.IsExistingTarget(c59479050.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向玩家发送'请选择要特殊召唤的卡'提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只符合条件的「No.」超量怪兽作为特殊召唤对象。
	local g=Duel.SelectTarget(tp,c59479050.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：预计特殊召唤选中的怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的 operation 函数：特殊召唤对象怪兽，若成功且本卡仍有超量素材，则选1个超量素材重叠到该怪兽下方，并触发去除素材的单体事件（注：缺少配套全局事件 RaiseEvent）。
function c59479050.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的墓地「No.」超量怪兽对象。
	local tc=Duel.GetFirstTarget()
	-- 确认对象卡与效果有关联后将其以表侧表示特殊召唤到自己场上，并检查是否特召成功。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0
		and c:IsRelateToEffect(e) and c:GetOverlayCount()>0 then
		-- 向玩家发送'请选择这张卡的超量素材'提示。
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(59479050,1))  --"请选择这张卡的超量素材"
		local mg=c:GetOverlayGroup():Select(tp,1,1,nil)
		local oc=mg:GetFirst():GetOverlayTarget()
		-- 将选中的这张卡的1个超量素材重叠到特殊召唤出来的怪兽下方作为超量素材。
		Duel.Overlay(tc,mg)
		-- 【真实脚本缺陷 YGO365】手动触发了单体事件 Duel.RaiseSingleEvent(oc,EVENT_DETACH_MATERIAL,e,0,0,0,0)，但缺少配套的全局事件 Duel.RaiseEvent(oc,EVENT_DETACH_MATERIAL,e,0,0,0,0)；ocgcore/operations.cpp 正常去除超量素材时会同时派发单体与全局 EVENT_DETACH_MATERIAL，缺少 RaiseEvent 会导致监听全局去除超量素材事件的效果无法触发。
		Duel.RaiseSingleEvent(oc,EVENT_DETACH_MATERIAL,e,0,0,0,0)
	end
end
-- ②效果的卡组过滤函数：筛选「升阶魔法」(0x95)魔法卡。
function c59479050.tdfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsSetCard(0x95)
end
-- ②效果的 target 函数：检查卡组存在「升阶魔法」魔法卡且卡组张数大于1。
function c59479050.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：自己卡组中存在至少1张「升阶魔法」魔法卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c59479050.tdfilter,tp,LOCATION_DECK,0,1,nil)
		-- 发动前提检查：自己卡组卡片数量必须大于1张。
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>1 end
end
-- ②效果的 operation 函数：从卡组选1张「升阶魔法」魔法卡，洗切卡组后将其置于卡组最上方并向双方确认。
function c59479050.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送'请选择要在卡组最上面放置的卡'提示。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(59479050,3))  --"请选择要在卡组最上面放置的卡"
	-- 让玩家从自己卡组选择1张「升阶魔法」魔法卡。
	local g=Duel.SelectMatchingCard(tp,c59479050.tdfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 先洗切自己的卡组。
		Duel.ShuffleDeck(tp)
		-- 将选中的「升阶魔法」魔法卡移动到卡组最上方（SEQ_DECKTOP）。
		Duel.MoveSequence(tc,SEQ_DECKTOP)
		-- 向双方确认卡组最上方的那1张卡。
		Duel.ConfirmDecktop(tp,1)
	end
end
