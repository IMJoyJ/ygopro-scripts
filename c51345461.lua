--ソードハンター
-- 效果：
-- 这张卡战斗破坏怪兽的战斗阶段结束时，墓地存在的那些怪兽作为攻击力上升200点的装备卡装备在这张卡上。
function c51345461.initial_effect(c)
	-- 这张卡战斗破坏怪兽的战斗阶段结束时，墓地存在的那些怪兽作为攻击力上升200点的装备卡装备在这张卡上。【问题】e1未设置SetCategory(CATEGORY_EQUIP)，且eqtg未申报CATEGORY_LEAVE_GRAVE、eqop未过滤王谷，另外缺少本回合是否战破过怪兽的Condition检查（虽不影响空发但会无谓触发）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(51345461,0))  --"装备"
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c51345461.eqtg)
	e1:SetOperation(c51345461.eqop)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选出本回合(tid)因战斗破坏(REASON_BATTLE)且破坏源是rc、同时未被禁止宣言(IsForbidden)的卡。
function c51345461.filter(c,rc,tid)
	return c:IsReason(REASON_BATTLE) and c:GetReasonCard()==rc and c:GetTurnID()==tid and not c:IsForbidden()
end
-- 效果目标函数eqtg：因必发诱发效果，发动检查直接返回true；随后获取双方墓地中符合条件的怪兽组并登记CATEGORY_EQUIP操作信息。【缺陷/YGO384】未设置CATEGORY_LEAVE_GRAVE的SetOperationInfo（如Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,g:GetCount(),0,0)），而王家长眠之谷的disop仅检查SPECIAL_SUMMON/TOHAND/TODECK/TOEXTRA/LEAVE_GRAVE/REMOVE而不检查CATEGORY_EQUIP，会导致王谷在场时无法自动无效本效果。
function c51345461.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 从双方墓地获取本回合被这张卡战斗破坏且未处于禁止宣言状态的怪兽组g。
	local g=Duel.GetMatchingGroup(c51345461.filter,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e:GetHandler(),Duel.GetTurnCount())
	-- 登记当前连锁的CATEGORY_EQUIP操作信息，记录待装备的怪兽组g及数量。【缺陷/YGO384】仅登记CATEGORY_EQUIP无法触发王家长眠之谷disop的自动无效，漏登记了CATEGORY_LEAVE_GRAVE。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,g:GetCount(),0,0)
end
-- 效果处理函数eqop：检查自己魔陷区空格与自身是否在场表侧表示，重新获取双方墓地符合条件的怪兽组；若数量为0或超过魔陷区空格则直接结束（符合官方FAQ fid=6097：无法全部装备时1只也不装备），否则逐张装备给自身并赋予EQUIP_LIMIT及攻击力上升200的效果，最后调用Duel.EquipComplete()。【缺陷/YGO384】结算获取墓地卡组未使用aux.NecroValleyFilter或NecroValleyNegateCheck，在王家长眠之谷适用时会违规将墓地怪兽装备上来。
function c51345461.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己魔法与陷阱区域的可用空格数ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if ft<=0 then return end
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 重新从双方墓地获取本回合被这张卡战斗破坏且未处于禁止宣言状态的怪兽组g。【缺陷/YGO384】对应SetTarget(eqtg)缺少可触发王家长眠之谷disop自动无效的SetOperationInfo(..., CATEGORY_LEAVE_GRAVE, ...)，且此处结算漏用aux.NecroValleyFilter / NecroValleyNegateCheck，导致王家长眠之谷在场时仍能违规从墓地把怪兽作为装备卡装备出来；应补上CATEGORY_LEAVE_GRAVE操作信息或使用aux.NecroValleyFilter/NecroValleyNegateCheck。
	local g=Duel.GetMatchingGroup(c51345461.filter,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e:GetHandler(),Duel.GetTurnCount())
	if g:GetCount()==0 then return end
	if g:GetCount()>ft then return end
	local tc=g:GetFirst()
	while tc do
		-- 将怪兽tc作为自己场上的装备卡装备给这张卡c，is_step=true表示分步处理需配合Duel.EquipComplete()完成，up=false保持原本表示形式。
		Duel.Equip(tp,tc,c,false,true)
		-- 作为装备卡装备在这张卡上。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c51345461.eqlimit)
		tc:RegisterEffect(e1)
		-- 作为攻击力上升200点的装备卡装备在这张卡上。
		local e2=Effect.CreateEffect(tc)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		e2:SetValue(200)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
	-- 在所有分步装备操作完成后统一触发装备完成时点与相关结算。
	Duel.EquipComplete()
end
-- 装备限制判定函数：仅允许该装备卡继续装备在效果Owner（即狩剑猎人自身）上。
function c51345461.eqlimit(e,c)
	return e:GetOwner()==c
end
