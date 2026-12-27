--ドロー・ディスチャージ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：对方的效果让对方抽卡时才能发动。对方抽到的那些卡全部确认。那之中有怪兽卡的场合，给与对方那个攻击力合计数值的伤害，确认的卡全部除外。
function c26557451.initial_effect(c)
	-- ①：对方的效果让对方抽卡时才能发动。对方抽到的那些卡全部确认。那之中有怪兽卡的场合，给与对方那个攻击力合计数值的伤害，确认的卡全部除外。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetCode(EVENT_DRAW)
	e1:SetCountLimit(1,26557451+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c26557451.condition)
	e1:SetTarget(c26557451.target)
	e1:SetOperation(c26557451.activate)
	c:RegisterEffect(e1)
end
-- 发动条件：确认是对方玩家(ep==1-tp)因对方的效果(r含REASON_EFFECT且rp==1-tp)进行抽卡。
function c26557451.condition(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and r&REASON_EFFECT~=0 and rp==1-tp
end
-- 发动检查与操作信息设置：确认自己能够除外卡片，将抽到的对方卡片组设为关联对象，并设置除外操作信息。
function c26557451.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动者(tp)是否能够除外卡片。
	if chk==0 then return Duel.IsPlayerCanRemove(tp) end
	local g=eg:Filter(Card.IsControler,nil,1-tp)
	-- 将对方刚才抽到的卡片组(g)设为当前连锁的关联对象（非取对象广义对象），以便处理时追踪这些卡是否仍在手卡且与效果有关联。
	Duel.SetTargetCard(g)
	-- 设置操作信息：预计从对方手卡进行除外操作(CATEGORY_REMOVE)，由于抽到的卡是否为怪兽尚未确认，数量暂填0。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,1-tp,LOCATION_HAND)
end
-- 效果处理函数：确认关联的所抽卡片；若其中有怪兽卡，则合计其攻击力并给与对方伤害，成功造成伤害后将确认的所有卡片除外，最后洗切对方手卡。
function c26557451.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁对象中仍与本效果有关联的卡片组（排除发动后离手卡等失去关联的卡）。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if #g>0 then
		-- 让自己确认对方抽到的那些关联卡片。
		Duel.ConfirmCards(tp,g)
		local sg=g:Filter(Card.IsType,nil,TYPE_MONSTER)
		if #sg>0 then
			local atk=0
			local tc=sg:GetFirst()
			while tc do
				atk=atk+math.max(tc:GetAttack(),0)
				tc=sg:GetNext()
			end
			-- 若合计攻击力大于0，则给与对方该数值的效果伤害并检查实际伤害值不为0。[真实缺陷/YGO402] e1 的 SetCategory 仅设置了 CATEGORY_REMOVE，未包含 CATEGORY_DAMAGE，导致依赖 CATEGORY_DAMAGE 检测伤害效果的诱发即时效果（如使用 aux.damcon1 / IsHasCategory(CATEGORY_DAMAGE) 的减伤或无效效果）无法连锁这张卡发动；正确写法应在 e1:SetCategory 中补上 CATEGORY_DAMAGE。
			if atk>0 and Duel.Damage(1-tp,atk,REASON_EFFECT)~=0 then
				-- 将确认的关联卡片组全部以表侧表示效果除外。
				Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
			end
		end
		-- 洗切对方玩家的手卡（使对方手卡中刚才确认过的卡片顺序重新随机化）。
		Duel.ShuffleHand(1-tp)
	end
end
