--神蝕む光 ティスティナ
-- 效果：
-- 10星怪兽×2
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡特殊召唤的场合才能发动。对方场上的里侧表示卡全部送去墓地。
-- ②：这张卡有「结晶神 提斯蒂娜」在作为超量素材的场合，1回合1次，把这张卡1个超量素材取除才能发动。这张卡的攻击力直到对方回合结束时上升2000。
-- ③：持有超量素材的这张卡被对方破坏的场合才能发动。从自己墓地把1只「提斯蒂娜」怪兽特殊召唤。
local s,id,o=GetID()
-- 卡片初始化：注册超量召唤手续（10星怪兽×2）、苏生限制，以及①②③三个效果和用于记录离场前超量素材数的辅助持续效果e4
function s.initial_effect(c)
	-- 定义超量召唤手续：使用2只10星怪兽作为超量素材
	aux.AddXyzProcedure(c,nil,10,2)
	c:EnableReviveLimit()
	-- 对应效果原文：这个卡名的①的效果1回合只能使用1次。①：这张卡特殊召唤的场合才能发动。对方场上的里侧表示卡全部送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"里侧卡送去墓地"
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	-- 对应效果原文：②：这张卡有「结晶神 提斯蒂娜」在作为超量素材的场合，1回合1次，把这张卡1个超量素材取除才能发动。这张卡的攻击力直到对方回合结束时上升2000。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"攻击力上升"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.atkcon)
	e2:SetCost(s.atkcost)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	-- 对应效果原文：③：持有超量素材的这张卡被对方破坏的场合才能发动。从自己墓地把1只「提斯蒂娜」怪兽特殊召唤。（【真实缺陷 / YGO265】此处e3:SetCategory(CATEGORY_SPECIAL_SUMMON)漏写了+CATEGORY_GRAVE_SPSUMMON，且第92行SetOperationInfo未标注tp,LOCATION_GRAVE，会导致《屋敷童》等检测墓地特召的效果无法连锁，详见第98行注释）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	-- 辅助持续效果（不入连锁，不可被无效）：在自身即将离场（EVENT_LEAVE_FIELD_P）时调用s.chk记录当前超量素材数到e3的label中，以供效果③在离场破坏后判定「持有超量素材的这张卡」
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_LEAVE_FIELD_P)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetLabelObject(e3)
	e4:SetOperation(s.chk)
	c:RegisterEffect(e4)
end
-- 筛选对方场上可被送去墓地的里侧表示卡
function s.tgfilter(c)
	return c:IsFacedown() and c:IsAbleToGrave()
end
-- 效果①的目标与发动判定：确认对方场上存在至少1张符合s.tgfilter的里侧表示卡，并登记将全部此类卡送去墓地的操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认对方场上（LOCATION_ONFIELD，含怪兽区与魔陷区）存在至少1张可送去墓地的里侧表示卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上当前所有符合s.tgfilter的里侧表示卡组g
	local g=Duel.GetMatchingGroup(s.tgfilter,tp,0,LOCATION_ONFIELD,nil)
	-- 登记操作信息：预计将卡片组g（共g:GetCount()张）送去墓地（CATEGORY_TOGRAVE）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,g:GetCount(),0,0)
end
-- 效果①的处理：在效果处理时重新获取对方场上全部可送去墓地的里侧表示卡并送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取对方场上所有符合s.tgfilter的里侧表示卡组g
	local g=Duel.GetMatchingGroup(s.tgfilter,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果原因（REASON_EFFECT）将g中的全部里侧表示卡送去墓地
	Duel.SendtoGrave(g,REASON_EFFECT)
end
-- 效果②的发动条件：检查这张卡的超量素材中是否存在卡号为86999951（「结晶神 提斯蒂娜」）的卡
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:GetOverlayGroup():IsExists(Card.IsCode,1,nil,86999951)
end
-- 效果②的发动代价：确认这张卡可取除1个超量素材，并以REASON_COST取除1个超量素材
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 效果②的处理：若这张卡仍在场上表侧表示且与本效果有关联，则给自身注册一个直到对方回合结束时攻击力上升2000的单一效果（【真实缺陷 / YGO401】第76行错误设置EFFECT_FLAG_CANNOT_DISABLE且第77行缺少+RESET_DISABLE，详见第77行注释）
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 对应效果②：这张卡的攻击力直到对方回合结束时上升2000。（【真实缺陷 / YGO401】第76行不应设置EFFECT_FLAG_CANNOT_DISABLE且第77行缺少+RESET_DISABLE，详见第77行注释）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		-- 【真实缺陷 / YGO401】第76行错误设置了EFFECT_FLAG_CANNOT_DISABLE且本行SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)缺少+RESET_DISABLE。原因：按本卡官方补充说明【②の効果について】明确记载「このカードの効果が無効になった場合、この効果の適用はなくなります」，且按官方OCG FAQ 18191，仅作用于自身的发动效果攻守变化在效果被无效时应失效且不再恢复。影响：在ocgcore中，EFFECT_FLAG_CANNOT_DISABLE会导致被《无限泡影》《效果遮蒙者》《技能抽取》等无效期间攻击力上升2000依然不消失；缺少RESET_DISABLE则会在临时无效结束后无法永久重置。正确思路：移除e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)，并改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
		e1:SetValue(2000)
		c:RegisterEffect(e1)
	end
end
-- 效果③的发动条件：确认破坏原因玩家为对方（1-tp）、离场前位于自己怪兽区域，且e4记录的离场前超量素材数大于0
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:GetReasonPlayer()==1-tp and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp) and e:GetLabel()>0
end
-- 效果③的苏生过滤：卡名含「提斯蒂娜」（0x1a4）且可被本效果特殊召唤
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1a4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果③的目标与发动判定：检查自己怪兽区有空位且自己墓地存在符合s.spfilter的怪兽，并登记特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地（LOCATION_GRAVE）中是否存在至少1只可被特殊召唤的「提斯蒂娜」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记操作信息：预计特殊召唤1只怪兽（【真实缺陷 / YGO265】第5、6参数写为0,0，未标注tp,LOCATION_GRAVE，且e3缺少CATEGORY_GRAVE_SPSUMMON，详见第98行注释）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 效果③的处理：若自己怪兽区仍有空位，则从自己墓地选1只受王家长眠之谷过滤影响的「提斯蒂娜」怪兽表侧特殊召唤（【真实缺陷 / YGO265】详见本行内第98行注释）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 再次检查自己怪兽区域是否仍有可用空位，若无则不进行处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 从自己墓地选择1只符合s.spfilter且不受《王家长眠之谷》影响的「提斯蒂娜」怪兽（不取对象）
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if #g>0 then
		-- 【真实缺陷 / YGO265】将选出的「提斯蒂娜」怪兽从墓地表侧特殊召唤。但本效果是非取对象从自己墓地特殊召唤怪兽的发动型效果，脚本却在第34行仅声明了CATEGORY_SPECIAL_SUMMON（漏写+CATEGORY_GRAVE_SPSUMMON），且在第92行调用Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)时未标注target_player=tp与target_param=LOCATION_GRAVE。影响：《屋敷童》《闭锁世界的冥神》等检测从墓地特殊召唤效果的卡片无法正常连锁本效果（参见官方FAQ fid=23215）。正确思路：第34行改为e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)，第92行改为Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 在自身即将离场时，将当前持有的超量素材数量写入关联效果e3的label中供破坏诱发条件判定
function s.chk(e,tp,eg,ep,ev,re,r,rp)
	e:GetLabelObject():SetLabel(e:GetHandler():GetOverlayCount())
end
